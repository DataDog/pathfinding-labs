#!/usr/bin/env python3
"""Audit report: required/helpful permission changes vs origin/main.

For every scenario touched by this branch, compares the starting
principal's Terraform grants and the README Starting Permissions section
between origin/main and HEAD, and prints per-scenario additions/removals.

Excludes by design:
  - the pl-recon-baseline managed policy (environment infrastructure —
    the grant extractor skips its attachment; the policy definition lives
    in the environment modules, outside scenario scope)
  - demo/solution/attack-map text changes (no permission content)
  - root main.tf wiring (no permission content)

Usage: python3 scripts/audit_permission_changes.py [ > report.md ]
       BASE_REF defaults to origin/main.
"""

import re
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import validate_permissions_sync as vps

REPO = Path(__file__).resolve().parent.parent
CLOUD_PARSER = REPO.parent / "pathfinding.cloud" / "scripts" / "generate-labs-json.py"

BASE = sys.argv[1] if len(sys.argv) > 1 else "origin/main"
HEAD = "HEAD"


def git(*args):
    r = subprocess.run(["git", *args], capture_output=True, text=True, cwd=REPO)
    if r.returncode != 0:
        raise RuntimeError(f"git {args}: {r.stderr[:200]}")
    return r.stdout


def materialize(ref, scenario_dir):
    """Copy a scenario dir's yaml+tf files at `ref` into a temp dir."""
    tmp = Path(tempfile.mkdtemp(prefix="audit_"))
    listing = git("ls-tree", "-r", "--name-only", ref, scenario_dir).splitlines()
    for f in listing:
        if f.endswith(".tf") or f.endswith(".yaml"):
            content = git("show", f"{ref}:{f}")
            dest = tmp / Path(f).name
            if not dest.exists():
                dest.write_text(content)
    return tmp


def tf_grants_at(ref, scenario_rel):
    """(user grants, role grants) dicts at a ref; role only if present."""
    tmp = materialize(ref, scenario_rel)
    ptype, plabel = vps.starting_principal(tmp)
    if not ptype:
        return None, None
    cmap = {}
    for tf in tmp.glob("*.tf"):
        for a in re.findall(r'"((?:[a-z0-9-]+):[A-Za-z0-9]+)"', tf.read_text()):
            cmap.setdefault(a.lower(), a)
    grants, _ = vps.tf_grants(tmp, ptype, plabel)
    user = {k: {cmap.get(a, a) for a in v} for k, v in grants.items()}
    role = None
    all_tf = "".join(t.read_text() for t in tmp.glob("*.tf"))
    if re.search(r'resource "aws_iam_role" "starting_role"\s*\{', all_tf):
        rg, _ = vps.tf_grants(tmp, "aws_iam_role", "starting_role")
        if rg["required"] or rg["helpful"]:
            role = {k: {cmap.get(a, a) for a in v} for k, v in rg.items()}
    return user, role


def readme_perms_at(ref, scenario_rel):
    """Parse the Starting Permissions section at a ref.

    Returns {(principal, group): set(actions)}.
    """
    import importlib.util
    spec = importlib.util.spec_from_file_location("genlabs", CLOUD_PARSER)
    gen = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gen)
    path = f"{scenario_rel}/README.md"
    try:
        txt = git("show", f"{ref}:{path}")
    except RuntimeError:
        return {}
    m = re.search(r"### Starting Permissions\n(.*?)(?=\n## |\Z)", txt, re.S)
    if not m:
        return {}
    parsed = gen.parse_starting_permissions_section(m.group(1))
    out = {}
    for p in parsed.get("principals", []):
        for grp in ("required", "helpful"):
            acts = {e["permission"] for e in p.get(grp) or [] if e.get("permission")}
            if acts:
                out[(p.get("name") or "(unnamed)", grp)] = acts
    return out


def fmt_block(label, added, removed):
    """Render one principal+group change as indented sub-bullets."""
    out = [f"- **{label}**"]
    if added:
        out.append("  - added:")
        for a in sorted(added, key=str.lower):
            out.append(f"    - `{a}`")
    if removed:
        out.append("  - removed:")
        for a in sorted(removed, key=str.lower):
            out.append(f"    - `{a}`")
    if not added and not removed:
        out.append("  - (unchanged)")
    return out


def main():
    changed_files = git("diff", "--name-only", BASE, HEAD, "--", "modules/scenarios").splitlines()
    scenario_dirs = sorted({str(Path(f).parent) for f in changed_files})
    # keep only scenario roots (have scenario.yaml at HEAD or BASE)
    scenarios = []
    for d in scenario_dirs:
        if (REPO / d / "scenario.yaml").exists():
            scenarios.append(d)
        else:
            try:
                git("show", f"{BASE}:{d}/scenario.yaml")
                scenarios.append(d)
            except RuntimeError:
                pass

    sys.path.insert(0, str(CLOUD_PARSER.parent))

    lines = []
    lines.append(f"# Permission changes vs {BASE}")
    lines.append("")
    lines.append("Per-scenario audit of required/helpful changes in Terraform and README.")
    lines.append("Excludes the pl-recon-baseline managed policy (environment infra), demo/solution")
    lines.append("text, and root wiring. `terraform` = the starting principal's policy statements")
    lines.append("(user, plus starting_role where the scenario is a user→role chain);")
    lines.append("`readme` = the published Starting Permissions section.")
    lines.append("")

    n_reported = 0
    for d in scenarios:
        u_base, r_base = tf_grants_at(BASE, d)
        u_head, r_head = tf_grants_at(HEAD, d)
        rd_base = readme_perms_at(BASE, d)
        rd_head = readme_perms_at(HEAD, d)

        tf_changes = []
        if u_base or u_head:
            for grp in ("required", "helpful"):
                b = (u_base or {}).get(grp, set())
                h = (u_head or {}).get(grp, set())
                added, removed = h - b, b - h
                if added or removed:
                    tf_changes.append((f"user {grp}", added, removed))
            if r_base or r_head:
                for grp in ("required", "helpful"):
                    b = (r_base or {}).get(grp, set())
                    h = (r_head or {}).get(grp, set())
                    added, removed = h - b, b - h
                    if added or removed:
                        tf_changes.append((f"starting_role {grp}", added, removed))

        rd_changes = []
        keys = set(rd_base) | set(rd_head)
        for (prin, grp) in sorted(keys):
            b = rd_base.get((prin, grp), set())
            h = rd_head.get((prin, grp), set())
            added, removed = h - b, b - h
            if added or removed:
                rd_changes.append((f"{prin} [{grp}]", added, removed))

        if not tf_changes and not rd_changes:
            continue

        n_reported += 1
        name = "/".join(Path(d).parts[2:])
        lines.append(f"## {name}")
        lines.append("")
        lines.append("**Terraform**")
        lines.append("")
        if tf_changes:
            for label, added, removed in tf_changes:
                lines.extend(fmt_block(label, added, removed))
        else:
            lines.append("- (no permission statement changes)")
        lines.append("")
        lines.append("**README**")
        lines.append("")
        if rd_changes:
            for label, added, removed in rd_changes:
                lines.extend(fmt_block(label, added, removed))
        else:
            lines.append("- (no Starting Permissions changes)")
        lines.append("")

    lines.insert(2, f"Scenarios with permission changes: {n_reported} of {len(scenarios)} touched.")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
