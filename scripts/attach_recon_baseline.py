#!/usr/bin/env python3
"""
Phase 1 sweep: attach pl-recon-baseline to every privesc scenario's starting principal.

Scope (per the plan doc): privesc families only — self-escalation, one-hop,
multi-hop (to-admin and to-bucket), cross-account, end-of-life. CTF,
tool-testing, CSPM and attack-simulation scenarios are opted out.

Recipe per scenario (identical to the pilot migration, see commit cae34a59):
1. variables.tf      += variable "recon_baseline_policy_arn"
2. principal TF file += aws_iam_{user,role}_policy_attachment "recon_baseline"
3. root main.tf      += recon_baseline_policy_arn = module.<env>_environment[0].recon_baseline_policy_arn

The ARN is passed as a variable (NOT a data-source lookup) so the apply-order
dependency is explicit — data sources resolve during plan, before the
environment module has created the policy.

Special cases handled in the table below; scenarios whose starting principal is
an environment-shared user (pl-pathfinding-starting-user-*) are covered by
attaching the baseline to those users in the dev/ops environment modules, not
by this script.

Usage:
    python3 attach_recon_baseline.py           # dry run: report only
    python3 attach_recon_baseline.py --apply  # modify files
"""

import argparse
import re
import subprocess
import sys
from pathlib import Path

import yaml

REPO = Path(__file__).resolve().parent.parent
SCENARIOS = REPO / "modules" / "scenarios" / "aws"
ROOT_MAIN = REPO / "main.tf"

PRIVESC_FAMILIES = ("privesc-self-escalation", "privesc-one-hop", "privesc-multi-hop")

# (No special cases currently: every in-scope scenario has a detectable
# starting principal. Scenarios whose starting principal is an external
# identity are in SKIP below.)
SPECIAL = {}

# Starting principal is an external GitHub identity — nothing to attach.
SKIP = {"cross-account/ops-to-prod/one-hop/github-oidc-cross-account-pivot"}

VAR_SNIPPET = '''

variable "recon_baseline_policy_arn" {
  description = "ARN of the pl-recon-baseline situational-awareness policy, created by the environment module and passed by the root module (a data-source lookup would resolve during plan, before the environment module has created the policy)"
  type        = string
}
'''

def attachment_snippet(rtype, label, provider):
    res = "user" if rtype == "aws_iam_user" else "role"
    return f'''

# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
resource "aws_iam_{res}_policy_attachment" "recon_baseline" {{
  provider   = {provider}
  {res}       = aws_iam_{rtype[7:]}.{label}.name
  policy_arn = var.recon_baseline_policy_arn
}}
'''

def find_scenarios():
    out = []
    for d in sorted(SCENARIOS.rglob("scenario.yaml")):
        rel = d.parent.relative_to(SCENARIOS)
        if rel.parts[0] == "cross-account":
            out.append((str(rel), d.parent))
        elif len(rel.parts) >= 3 and rel.parts[1] in PRIVESC_FAMILIES:
            out.append((str(rel), d.parent))
        elif rel.parts[0] == "end-of-life-privesc-paths":
            out.append((str(rel), d.parent))
    return out

def declared_principal(d):
    try:
        meta = yaml.safe_load(d.joinpath("scenario.yaml").read_text())
    except Exception:
        return None, None
    reqs = meta.get("permissions", {}).get("required", [])
    return (reqs[0].get("principal"), reqs[0].get("principal_type")) if reqs else (None, None)

def principal_resource(d, declared):
    """Return (label, rtype, tf_file, provider) for the starting principal."""
    rel = str(d.relative_to(SCENARIOS))
    if rel in SPECIAL:
        label, rtype, provider, _ = SPECIAL[rel]
        for tf in d.glob("*.tf"):
            if f'resource "{rtype}" "{label}"' in tf.read_text():
                return label, rtype, tf, provider
        return None

    # 1) declared principal matched against resource name attributes
    #    (expand pl-${var.environment}- to pl-prod-; single-account scenarios
    #    are all instantiated with environment="prod")
    if declared and "{" not in declared:
        wanted = declared
        wanted_exp = declared.replace("pl-prod-", "pl-${var.environment}-")
        for tf in d.glob("*.tf"):
            txt = tf.read_text()
            for m in re.finditer(r'resource "(aws_iam_user|aws_iam_role)" "([^"]+)"[^}]*?name\s*=\s*"([^"]+)"', txt, re.S):
                rtype, label, rname = m.groups()
                if rname in (wanted, wanted_exp):
                    blk = txt[m.start():m.start() + 600]
                    prov = re.search(r"provider\s*=\s*(aws\.\w+)", blk)
                    prov = prov.group(1) if prov else "aws.prod"
                    return label, rtype, tf, prov

    # 2) fallback: the scenario's own starting_user / starting_role resource
    for label, rtype in (("starting_user", "aws_iam_user"), ("starting_role", "aws_iam_role")):
        for tf in d.glob("*.tf"):
            txt = tf.read_text()
            m = re.search(rf'resource "{rtype}" "{label}"\s*\{{', txt)
            if m:
                blk = txt[m.start():m.start() + 600]
                prov = re.search(r"provider\s*=\s*(aws\.\w+)", blk)
                prov = prov.group(1) if prov else "aws.prod"
                return label, rtype, tf, prov
    return None

def env_module_for(provider, rel):
    if rel in SPECIAL:
        return SPECIAL[rel][3]
    return {"aws.prod": "prod", "aws.dev": "dev", "aws.operations": "ops"}.get(provider, "prod")

def wire_root(rel, env):
    """Append the ARN arg to the scenario's module block in root main.tf."""
    src = f"./modules/scenarios/aws/{rel}"
    txt = ROOT_MAIN.read_text()
    m = re.search(rf'module "[^"]+" \{{[^}}]*?source = "{re.escape(src)}"[^}}]*?\}}', txt, re.S)
    if not m:
        return False, "module block not found in root main.tf"
    block = m.group(0)
    if "recon_baseline_policy_arn" in block:
        return True, "already wired"
    arg = f"  recon_baseline_policy_arn = module.{env}_environment[0].recon_baseline_policy_arn\n"
    new_block = block.rstrip("\n") + "\n" + arg.rstrip("\n") + "\n}"
    txt = txt.replace(block, new_block, 1)
    ROOT_MAIN.write_text(txt)
    return True, "wired"

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", action="store_true")
    args = ap.parse_args()

    done, skipped, failed = [], [], []
    for rel, d in find_scenarios():
        if rel in SKIP:
            skipped.append((rel, "external starting identity (GitHub OIDC)"))
            continue
        if any('variable "recon_baseline_policy_arn"' in t.read_text() for t in d.glob("*.tf")):
            skipped.append((rel, "already attached (pilot)"))
            continue
        found = principal_resource(d, declared_principal(d)[0])
        if not found:
            failed.append((rel, "starting principal not found"))
            continue
        label, rtype, tf_file, provider = found
        env = env_module_for(provider, rel)

        var_file = d / "variables.tf"
        if not var_file.exists():
            failed.append((rel, "no variables.tf"))
            continue

        if args.apply:
            var_file.write_text(var_file.read_text() + VAR_SNIPPET)
            tf_file.write_text(tf_file.read_text() + attachment_snippet(rtype, label, provider))
            ok, why = wire_root(rel, env)
            if not ok:
                failed.append((rel, why)); continue
            r = subprocess.run(["terraform", "fmt", str(var_file), str(tf_file), str(ROOT_MAIN)],
                               capture_output=True, text=True)
            if r.returncode != 0:
                failed.append((rel, "terraform fmt: " + r.stderr[:100])); continue
        done.append((rel, f"{rtype}/{label} provider={provider} env={env}"))

    print(f"{'APPLIED' if args.apply else 'WOULD APPLY'}: {len(done)}")
    for rel, info in done: print(f"  {rel}  ({info})")
    print(f"skipped: {len(skipped)}")
    for rel, why in skipped: print(f"  {rel}  ({why})")
    print(f"FAILED/manual: {len(failed)}")
    for rel, why in failed: print(f"  {rel}  ({why})")
    sys.exit(1 if failed else 0)

if __name__ == "__main__":
    main()
