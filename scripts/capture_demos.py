#!/usr/bin/env python3
"""
Full demo capture pipeline for currently enabled scenarios.

Steps:
  1. Query `plabs scenarios list --enabled` to get enabled lab IDs
  2. Run demo_attack.sh for each via run_demos.py  (raw output -> /tmp)
  3. Redact credentials and account IDs via redact_transcripts.py
  4. Copy redacted transcripts into pathfinding.cloud/docs/labs/demo-transcripts/
  5. Regenerate pathfinding.cloud labs JSON (hasDemoTranscript detection)

Usage:
    python capture_demos.py
    python capture_demos.py --dry-run      # show plan, make no changes
    python capture_demos.py --skip-run     # skip step 2 (re-use existing raw files in /tmp)
    python capture_demos.py --skip-json    # skip step 5 (don't regenerate JSON)
"""

import argparse
import re
import subprocess
import sys
from pathlib import Path

try:
    import yaml as _yaml
except ImportError:
    _yaml = None

# ---------------------------------------------------------------------------
# Repo layout (this script lives in pathfinding-labs/scripts/)
# ---------------------------------------------------------------------------
LABS_REPO   = Path(__file__).resolve().parent.parent
CLOUD_REPO  = LABS_REPO.parent / "pathfinding.cloud"
PLABS_BIN   = LABS_REPO / "plabs"
SCRIPTS_DIR = LABS_REPO / "scripts"
DEMOS_DIR   = CLOUD_REPO / "docs" / "labs" / "demo-transcripts"
RAW_DIR     = Path("/tmp/pathfinding-demos-raw")

PLABS_CONFIG_PATH   = Path.home() / ".plabs" / "plabs.yaml"
PLABS_MANAGED_REPO  = Path.home() / ".plabs" / "pathfinding-labs"

RUN_DEMOS_SCRIPT    = SCRIPTS_DIR / "run_demos.py"
REDACT_SCRIPT       = SCRIPTS_DIR / "redact_transcripts.py"
GENERATE_JSON_SCRIPT = CLOUD_REPO / "scripts" / "generate-labs-json.py"


def check_prerequisites():
    """Verify required files and repos exist before starting."""
    ok = True
    if not PLABS_BIN.exists():
        print(f"ERROR: plabs binary not found at {PLABS_BIN}")
        print(f"       Run: cd {LABS_REPO} && make build")
        ok = False
    if not CLOUD_REPO.exists():
        print(f"ERROR: pathfinding.cloud repo not found at {CLOUD_REPO}")
        ok = False
    if not RUN_DEMOS_SCRIPT.exists():
        print(f"ERROR: {RUN_DEMOS_SCRIPT} not found")
        ok = False
    if not REDACT_SCRIPT.exists():
        print(f"ERROR: {REDACT_SCRIPT} not found")
        ok = False
    if not GENERATE_JSON_SCRIPT.exists():
        print(f"ERROR: {GENERATE_JSON_SCRIPT} not found")
        ok = False
    return ok


def get_plabs_terraform_dir() -> Path:
    """Return the directory where plabs runs terraform (i.e. where the state lives).

    Reads the active workspace from plabs.yaml and resolves the correct path:
      - dev mode with dev_mode_path → local repo (dev_mode_path)
      - default workspace, no dev mode → ~/.plabs/pathfinding-labs/
      - named workspace, no dev mode → ~/.plabs/workspaces/{name}/pathfinding-labs/

    Demo scripts use a `cd` up to the repo root to reach the terraform root, so they
    must be executed from within this directory tree.
    """
    if _yaml is not None and PLABS_CONFIG_PATH.exists():
        try:
            with open(PLABS_CONFIG_PATH) as f:
                config = _yaml.safe_load(f) or {}
            active = config.get("active_workspace", "default")
            workspace = (config.get("workspaces") or {}).get(active, {})
            if workspace.get("dev_mode") and workspace.get("dev_mode_path"):
                p = Path(workspace["dev_mode_path"])
                if p.exists():
                    return p
            if active and active != "default":
                return Path.home() / ".plabs" / "workspaces" / active / "pathfinding-labs"
        except Exception:
            pass
    return PLABS_MANAGED_REPO


def get_enabled_unique_ids() -> list[str]:
    """Run `plabs status` and extract UniqueIDs of enabled scenarios.

    Parses lines like:
        * iam-001-to-admin     deployed
        * sts-001-to-admin     deployed ⚠ demo active
    Returns a list of UniqueIDs, e.g. ['iam-001-to-admin', 'sts-001-to-admin']
    """
    result = subprocess.run(
        [str(PLABS_BIN), "status"],
        cwd=str(LABS_REPO),
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        print(f"ERROR: plabs status failed:\n{result.stderr}", file=sys.stderr)
        sys.exit(1)

    unique_ids = []
    in_enabled_section = False
    for line in result.stdout.splitlines():
        if "Enabled Scenarios" in line:
            in_enabled_section = True
            continue
        if in_enabled_section:
            match = re.match(r"\s*\*\s+([\w\-+]+)", line)
            if match:
                unique_ids.append(match.group(1))
            elif line.strip().startswith("---"):
                # Next section started
                in_enabled_section = False

    return unique_ids


def uniqueid_to_slug(uid: str) -> str:
    """Convert a plabs UniqueID to a pathfinding.cloud URL slug.

    Mirrors generate_slug() in pathfinding.cloud/scripts/generate-labs-json.py:
      - {cloud-id}-to-bucket → {cloud-id}-to-bucket  (suffix kept)
      - {cloud-id}-to-admin  → {cloud-id}             (suffix dropped)
      - {cloud-id}-{other}   → {cloud-id}             (suffix dropped)
    """
    if uid.endswith("-to-bucket"):
        return uid
    idx = uid.rfind("-to-")
    if idx != -1:
        return uid[:idx]
    return uid


def run_step(description: str, cmd: list[str], dry_run: bool, cwd: str = None) -> bool:
    """Print and optionally run a shell command. Returns True on success."""
    print(f"\n{'[dry-run] ' if dry_run else ''}$ {' '.join(str(c) for c in cmd)}")
    if dry_run:
        return True
    result = subprocess.run(cmd, cwd=cwd)
    if result.returncode != 0:
        print(f"ERROR: {description} failed (exit {result.returncode})", file=sys.stderr)
        return False
    return True


def main():
    parser = argparse.ArgumentParser(
        description="Full demo capture pipeline for enabled pathfinding-labs scenarios.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    parser.add_argument("--dry-run",   action="store_true", help="Print plan without executing")
    parser.add_argument("--skip-run",  action="store_true", help="Skip running demo scripts (re-use existing raw files in /tmp)")
    parser.add_argument("--skip-json", action="store_true", help="Skip regenerating pathfinding.cloud labs JSON")
    parser.add_argument("--workers",    type=int, default=4, metavar="N", help="Concurrent demo workers (default: 4)")
    parser.add_argument("--no-cleanup", action="store_true", help="Skip cleanup_attack.sh after each demo")
    parser.add_argument("--force", action="store_true", help="Re-run demos even if a redacted transcript already exists in pathfinding.cloud")
    parser.add_argument("--labs", nargs="+", metavar="SLUG", help="Run only these labs (by pathfinding.cloud slug, e.g. cloudformation-002). Skips plabs status query.")
    parser.add_argument(
        "--labs-source-dir", metavar="PATH", default=str(LABS_REPO),
        help=f"Path to pathfinding-labs repo (default: {LABS_REPO})",
    )
    args = parser.parse_args()

    if not check_prerequisites():
        sys.exit(1)

    # ------------------------------------------------------------------
    # Step 1: Get enabled scenarios (or use --labs override)
    # ------------------------------------------------------------------
    if args.labs:
        # User specified slugs directly — skip plabs status
        slugs = args.labs
        unique_ids = slugs  # run_demos.py accepts slugs directly
        print(f"Step 1: Using --labs override ({len(slugs)} lab(s)):")
        for slug in slugs:
            print(f"    {slug}")
    else:
        print("Step 1: Querying enabled scenarios from plabs...")
        unique_ids = get_enabled_unique_ids()

        if not unique_ids:
            print("No enabled scenarios found. Enable some with: plabs enable <id>")
            sys.exit(0)

        slugs = [uniqueid_to_slug(uid) for uid in unique_ids]

        print(f"  Found {len(unique_ids)} enabled scenario(s):")
        for uid, slug in zip(unique_ids, slugs):
            print(f"    {uid:<45} → slug: {slug}")

    # ------------------------------------------------------------------
    # Filter: skip slugs that already have a redacted transcript
    # ------------------------------------------------------------------
    if not args.force and not args.skip_run:
        pending_pairs = []
        for uid, slug in zip(unique_ids, slugs):
            dest = DEMOS_DIR / f"{slug}.txt"
            if dest.exists():
                print(f"  Skipping {slug} — transcript already exists at {dest}")
            else:
                pending_pairs.append((uid, slug))

        if not pending_pairs:
            print("\nAll transcripts already captured. Use --force to re-run them.")
            sys.exit(0)

        skipped = len(unique_ids) - len(pending_pairs)
        if skipped:
            print(f"  {skipped} skipped, {len(pending_pairs)} to run.")

        unique_ids = [uid for uid, _ in pending_pairs]
        slugs = [slug for _, slug in pending_pairs]

    # ------------------------------------------------------------------
    # Step 2: Run demo scripts
    # ------------------------------------------------------------------
    if not args.skip_run:
        print(f"\nStep 2: Running demo scripts -> {RAW_DIR}")
        terraform_dir = get_plabs_terraform_dir()
        cmd = ([sys.executable, str(RUN_DEMOS_SCRIPT), "--labs"] + slugs
               + ["--output-dir", str(RAW_DIR), "--workers", str(args.workers),
                  "--terraform-dir", str(terraform_dir)])
        if args.no_cleanup:
            cmd.append("--no-cleanup")
        ok = run_step("run_demos", cmd, dry_run=args.dry_run)
        if not ok and not args.dry_run:
            print("WARNING: Some demos failed. Continuing with redaction of whatever was captured.")
    else:
        print(f"\nStep 2: Skipped (--skip-run). Using existing files in {RAW_DIR}")

    # ------------------------------------------------------------------
    # Step 3: Redact - process only the files for the target slugs so that
    # stale transcripts from other labs sitting in RAW_DIR don't get copied
    # into pathfinding.cloud as a side effect.
    # ------------------------------------------------------------------
    print(f"\nStep 3: Redacting transcripts -> {DEMOS_DIR}")
    if not args.dry_run:
        DEMOS_DIR.mkdir(parents=True, exist_ok=True)

    redact_ok = True
    for slug in slugs:
        raw_file = RAW_DIR / f"{slug}.txt"
        if not raw_file.exists():
            if not args.skip_run:
                print(f"  WARNING: expected transcript not found: {raw_file}", file=sys.stderr)
            continue
        ok = run_step(
            f"redact_transcripts ({slug})",
            [sys.executable, str(REDACT_SCRIPT), str(raw_file), "--output-dir", str(DEMOS_DIR)],
            dry_run=args.dry_run,
        )
        if not ok:
            redact_ok = False

    if not redact_ok and not args.dry_run:
        sys.exit(1)

    # ------------------------------------------------------------------
    # Step 4: Regenerate labs JSON
    # ------------------------------------------------------------------
    if not args.skip_json:
        print(f"\nStep 4: Regenerating pathfinding.cloud labs JSON...")
        ok = run_step(
            "generate-labs-json",
            [sys.executable, str(GENERATE_JSON_SCRIPT), "--source-dir", args.labs_source_dir],
            dry_run=args.dry_run,
            cwd=str(CLOUD_REPO),
        )
        if not ok and not args.dry_run:
            sys.exit(1)
    else:
        print("\nStep 4: Skipped (--skip-json)")

    print(f"\n{'[dry-run] ' if args.dry_run else ''}Done.")
    if not args.dry_run:
        print(f"  Transcripts committed to: {DEMOS_DIR}")
        print(f"  Run the dev server to verify: cd {CLOUD_REPO}/docs && python3 dev-server.py")


if __name__ == "__main__":
    main()
