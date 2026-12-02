#!/usr/bin/env python3
"""Sync README 'Starting Permissions' sections with the Terraform reality.

pathfinding.cloud's labs catalog publishes per-lab permissions parsed from
each scenario README's ### Starting Permissions section (NOT scenario.yaml —
see REALISTIC-LAB-TESTING-PLAN.md). After the baseline sweep and the
permissions-sync review rounds moved actions between required/helpful and
added discovery permissions, the READMEs are the stale artifact.

For every in-scope privesc scenario:
  1. Extract the starting principal's Terraform grants (required + helpful,
     bucketed by RequiredFor*/HelpfulFor* Sids — same logic as
     validate_permissions_sync.py).
  2. Parse the README's Starting Permissions bullets (v3 and v4 formats),
     keeping existing bullet text (descriptions survive).
  3. Rewrite the starting principal's bullet lists to match Terraform:
     dropped actions removed, new actions added with descriptions from the
     existing bullet, scenario.yaml purpose text, or a generated default.
     Other principals' groups (chain scenarios) are left untouched.
  4. Ensure the uniform pl-recon-baseline note under the section heading.

Validated afterwards by re-parsing every updated README with the site
generator's own parser (scripts/generate-labs-json.py in pathfinding.cloud).
"""

import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import validate_permissions_sync as vps
import yaml

REPO = Path(__file__).resolve().parent.parent
CLOUD_PARSER = REPO.parent / "pathfinding.cloud" / "scripts" / "generate-labs-json.py"

PURPOSES = {
    "s3:ListAllMyBuckets": "discover S3 buckets in the account",
    "s3:ListBucket": "list objects in the target bucket",
    "ec2:DescribeInstances": "discover EC2 instances",
    "ec2:DescribeInstanceAttribute": "inspect instance attributes",
    "ec2:DescribeLaunchTemplates": "discover launch templates",
    "ec2:DescribeLaunchTemplateVersions": "inspect launch template versions",
    "ec2:CreateTags": "tag resources created during the attack",
    "autoscaling:SetDesiredCapacity": "scale the target group to trigger the launch template",
    "sagemaker:CreatePresignedNotebookInstanceUrl": "generate a URL to access the notebook instance terminal",
    "ssm:TerminateSession": "end sessions created during the attack",
    "ssm:ListCommandInvocations": "retrieve command output",
    "ssm:DescribeInstanceInformation": "discover SSM-managed instances",
    "iam:ListAccessKeys": "inspect access keys on the target user",
    "iam:GetLoginProfile": "check whether the target user has a login profile",
    "iam:GetUser": "view user details",
    "iam:ListUsers": "discover users in the account",
    "iam:GetPolicyVersion": "read policy document versions",
    "iam:ListPolicyVersions": "enumerate policy versions",
    "iam:ListServices": "enumerate services for group policies",
    "ecs:ListServices": "discover services and confirm enableExecuteCommand",
    "ecs:DescribeServices": "inspect service configuration",
    "ec2:DescribeIamInstanceProfileAssociations": "map instances to their instance profiles",
}

BASELINE_NOTE = ("*Every starting principal also carries the `pl-recon-baseline` "
                 "situational-awareness policy (read-only IAM enumeration) so a blind "
                 "player can discover attack paths.*")

HEADER_RE = re.compile(r"^(\*\*(?:Required|Helpful)\*\*)(?:\s*\(`([^`]+)`\))?\s*:\s*$")
BULLET_RE = re.compile(r"^-\s+`([^`]+)`(.*)$")


def scenario_dirs():
    out = []
    for sy in sorted(vps.SCENARIOS.rglob("scenario.yaml")):
        d = sy.parent
        if any(x in str(d) for x in vps.EXCLUDE_SUBSTR):
            continue
        if "/ctf/" in str(d):
            continue
        out.append(d)
    return out


def casing_map(d):
    """lowercase action -> original-cased action, from the scenario's Terraform."""
    out = {}
    for tf in d.glob("*.tf"):
        for a in re.findall(r'"((?:[a-z0-9-]+):[A-Za-z0-9]+)"', tf.read_text()):
            out.setdefault(a.lower(), a)
    return out


def yaml_purposes(d):
    try:
        meta = yaml.safe_load((d / "scenario.yaml").read_text())
    except Exception:
        return {}
    out = {}
    for bucket in ("required", "helpful"):
        for entry in (meta.get("permissions") or {}).get(bucket) or []:
            for p in entry.get("permissions") or []:
                if p.get("permission"):
                    out.setdefault(p["permission"].lower(), p.get("purpose"))
    return out


def sync_readme(d):
    readme = d / "README.md"
    if not readme.exists():
        return None
    txt = readme.read_text()

    m = re.search(r"^### Starting Permissions\s*$", txt, re.M)
    if not m:
        return None
    sec_start = m.end()
    nxt = re.search(r"^## ", txt[sec_start:], re.M)
    sec_end = sec_start + (nxt.start() if nxt else len(txt[sec_start:]))
    section = txt[sec_start:sec_end]

    # split section into lines; identify the starting principal's groups
    lines = section.splitlines(keepends=True)
    # find group header line indexes; the first header defines principal 0
    headers = [(i, HEADER_RE.match(l.strip())) for i, l in enumerate(lines)]
    headers = [(i, mm) for i, mm in headers if mm]
    if not headers:
        return None
    first_principal_key = headers[0][1].group(2) or ""
    # boundaries of the starting principal's groups: until a header with a
    # DIFFERENT principal key (or end of section)
    own_bounds = []
    for i, mm in headers:
        if (mm.group(2) or "") != first_principal_key:
            break
        own_bounds.append(i)

    ptype, plabel = vps.starting_principal(d)
    if not ptype:
        return None
    grants, _ = vps.tf_grants(d, ptype, plabel)
    if not grants["required"] and not grants["helpful"]:
        return None
    # restore original casing (tf_grants normalizes to lowercase)
    cmap = casing_map(d)
    grants = {k: {cmap.get(a, a) for a in v} for k, v in grants.items()}

    # classify every group header in the section: user / role (chain) / other
    role_name_str = None
    all_groups = []  # (line_index, grp, principal_kind)
    for i, mm in headers:
        pname = mm.group(2) or ""
        grp = "required" if "Required" in lines[i] else "helpful"
        if pname == first_principal_key:
            all_groups.append((i, grp, "user"))
        else:
            all_groups.append((i, grp, "other"))

    # chain scenarios (see below) may reclassify 'other' groups as the role's
    existing = {}   # lower(action) -> [bullet bodies, ...]
    group_of = {}   # lower(action) -> 'required'|'helpful'
    own_idx = [i for i, g, k in all_groups if k == "user"]

    # chain scenarios: user's required includes sts:AssumeRole and the
    # scenario has a starting_role carrying the exploit permissions —
    # render the role as a second principal group (v4 multi-principal format).
    chain_role = None
    if ptype == "aws_iam_user" and "sts:assumerole" in {a.lower() for a in grants["required"]}:
        for tf in d.glob("*.tf"):
            if re.search(r'resource "aws_iam_role" "starting_role"\s*\{', tf.read_text()):
                role_grants, _ = vps.tf_grants(d, "aws_iam_role", "starting_role")
                if role_grants["required"]:
                    nm = re.search(
                        r'resource "aws_iam_role" "starting_role"[^}]*?name\s*=\s*"([^"]+)"',
                        "".join(t.read_text() for t in d.glob("*.tf")), re.S)
                    if nm:
                        chain_role = (nm.group(1).replace("pl-${var.environment}-", "pl-prod-"),
                                      {k: {cmap.get(a, a) for a in v} for k, v in role_grants.items()})
                break
    role_groups_existing = False
    if chain_role:
        role_name_str = chain_role[0]
        for idx, (i, grp, kind) in enumerate(all_groups):
            pname = headers_headers = re.search(r"\(`([^`]+)`\)", lines[i])
            pname = pname.group(1) if pname else ""
            if pname == role_name_str:
                all_groups[idx] = (i, grp, "role")
                role_groups_existing = True

    for i, grp, kind in all_groups:
        if kind == "other":
            continue
        for j in range(i + 1, len(lines)):
            if HEADER_RE.match(lines[j].strip()):
                break
            bm = BULLET_RE.match(lines[j].strip())
            if bm:
                act, rest = bm.group(1), bm.group(2)
                existing.setdefault(act.lower(), []).append(f"`{act}`{rest}")
                group_of.setdefault(act.lower(), grp)

    yp = yaml_purposes(d)
    changed = False

    def build_bullets(grp_key, tf_actions, allow_existing=True):
        nonlocal changed
        tf_lower = {a.lower() for a in tf_actions}
        out_lines, seen = [], set()
        # keep ALL existing bullets (including resource-scoped variants) for
        # actions still granted
        if allow_existing:
            for low, bodies in existing.items():
                if group_of[low] == grp_key and low in tf_lower and low not in seen:
                    for b in bodies:
                        out_lines.append(f"- {b.rstrip()}\n")
                    seen.add(low)
        for act in sorted(tf_actions, key=str.lower):
            low = act.lower()
            if low in seen:
                continue
            desc = yp.get(low) or PURPOSES.get(act) or PURPOSES.get(low) or next((v for k, v in PURPOSES.items() if k.lower() == low), None)
            if grp_key == "required":
                if low in existing and group_of.get(low) == "helpful" and allow_existing:
                    for b in existing[low]:
                        out_lines.append(f"- {b.rstrip()}\n")
                elif desc:
                    out_lines.append(f"- `{act}` -- {desc}\n")
                else:
                    out_lines.append(f"- `{act}` -- required for the exploitation path\n")
            else:
                if low in existing and group_of.get(low) == "required" and allow_existing:
                    for b in existing[low]:
                        dm = re.match(r"`([^`]+)`(?:\s+on\s+`[^`]+`)?(?:\s+--\s+(.+))?", b)
                        desc2 = dm.group(2) if dm and dm.group(2) else (desc or "support permission for discovery or execution")
                        out_lines.append(f"- `{act}` -- {desc2}\n")
                elif desc:
                    out_lines.append(f"- `{act}` -- {desc}\n")
                else:
                    out_lines.append(f"- `{act}` -- support permission for discovery or execution\n")
            changed = True
        for low in existing:
            if group_of[low] == grp_key and low not in tf_lower and allow_existing:
                changed = True
        return out_lines

    # rebuild: lines up to first header, then each group with new bullets
    new_lines = []
    if BASELINE_NOTE not in section:
        new_lines.append("\n" + BASELINE_NOTE + "\n")
        changed = True
    cursor = 0
    for i, grp, kind in all_groups:
        j = i + 1
        while j < len(lines) and not HEADER_RE.match(lines[j].strip()):
            j += 1
        new_lines.extend(lines[cursor:i])
        if kind == "other":
            new_lines.extend(lines[i:j])  # copy header + bullets verbatim
            cursor = j
            continue
        new_lines.append(lines[i])  # keep the header line
        if kind == "user":
            tf_actions = grants[grp]
        else:
            tf_actions = chain_role[1][grp]
        bullets = build_bullets(grp, tf_actions)
        if bullets:
            new_lines.extend(bullets)
        new_lines.append("\n")
        cursor = j
    # chain scenarios with no existing role group: append one
    if chain_role and not role_groups_existing:
        role_name, role_grants = chain_role
        new_lines.append(f"**Required** (`{role_name}`):\n")
        role_bullets = build_bullets("required", role_grants["required"], allow_existing=True)
        new_lines.extend(role_bullets or ["- *(see Terraform)\n"])
        new_lines.append("\n")
        changed = True
    new_lines.extend(lines[cursor:])

    new_section = "".join(new_lines)
    if changed:
        txt = txt[:sec_start] + new_section + txt[sec_end:]
        readme.write_text(txt)
        return True
    return False


def main():
    sys.path.insert(0, str(CLOUD_PARSER.parent))
    import importlib.util
    spec = importlib.util.spec_from_file_location("genlabs", CLOUD_PARSER)
    gen = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gen)

    updated, errors = [], []
    for d in scenario_dirs():
        try:
            r = sync_readme(d)
        except Exception as e:
            errors.append((str(d), str(e)[:120]))
            continue
        if r:
            # validate with the site generator's own parser
            txt = (d / "README.md").read_text()
            sec = re.search(r"### Starting Permissions\n(.*?)(?=\n## |\Z)", txt, re.S)
            parsed = gen.parse_starting_permissions_section(sec.group(1) if sec else "")
            if not parsed.get("principals"):
                errors.append((str(d), "post-update parse returned no principals"))
                continue
            updated.append(d.name + f" [{d.parent.name}]")

    print(f"READMEs updated: {len(updated)}")
    for u in updated:
        print("  ", u)
    print(f"errors: {len(errors)}")
    for e in errors:
        print("  !", e)


if __name__ == "__main__":
    main()
