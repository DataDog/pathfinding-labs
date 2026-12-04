#!/usr/bin/env python3
"""Sync README 'Starting Permissions' sections with the Terraform reality.

pathfinding.cloud's labs catalog publishes per-lab permissions parsed from
each scenario README's ### Starting Permissions section (NOT scenario.yaml —
see REALISTIC-LAB-TESTING-PLAN.md).

For every in-scope privesc scenario:
  1. Extract the starting principal's Terraform grants (required + helpful,
     bucketed by RequiredFor*/HelpfulFor* Sids — same logic as
     validate_permissions_sync.py; casing restored from the TF source).
  2. Parse the README's Starting Permissions groups (v3/v4), keyed per
     principal+group so bullets are never duplicated across principals.
  3. Rebuild the starting principal's bullet lists to match Terraform:
     - kept actions keep ALL their resource-scoped bullets verbatim
     - actions granted in Terraform but absent get generated bullets
     - actions no longer granted are removed
     - required<->helpful moves reuse the existing bullet's description
  4. Chain scenarios (user's required includes sts:AssumeRole and a
     starting_role carries the exploit permission): the role's group is
     rebuilt in place (or appended if absent) — v4 multi-principal format.
  5. Ensure the uniform pl-recon-baseline note under the section heading.

Idempotent: re-running on an already-synced README produces no changes.
Validated by re-parsing every updated README with the site generator's own
parser (scripts/generate-labs-json.py in pathfinding.cloud).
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


def principal_grants(d, ptype, plabel, cmap):
    grants, _ = vps.tf_grants(d, ptype, plabel)
    return {k: {cmap.get(a, a) for a in v} for k, v in grants.items()}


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
    lines = section.splitlines(keepends=True)

    # group headers in document order
    headers = []
    for i, l in enumerate(lines):
        mm = HEADER_RE.match(l.strip())
        if mm:
            headers.append((i, mm))
    if not headers:
        return None

    ptype, plabel = vps.starting_principal(d)
    if not ptype:
        return None
    cmap = casing_map(d)
    grants = principal_grants(d, ptype, plabel, cmap)
    if not grants["required"] and not grants["helpful"]:
        return None

    # chain detection
    chain_role = None
    if ptype == "aws_iam_user" and "sts:assumerole" in {a.lower() for a in grants["required"]}:
        all_tf = "".join(t.read_text() for t in d.glob("*.tf"))
        if re.search(r'resource "aws_iam_role" "starting_role"\s*\{', all_tf):
            role_grants, _ = vps.tf_grants(d, "aws_iam_role", "starting_role")
            if role_grants["required"]:
                nm = re.search(
                    r'resource "aws_iam_role" "starting_role"[^}]*?name\s*=\s*"([^"]+)"', all_tf, re.S)
                if nm:
                    role_name = nm.group(1).replace("pl-${var.environment}-", "pl-prod-")
                    chain_role = (role_name, {k: {cmap.get(a, a) for a in v} for k, v in role_grants.items()})

    # classify groups by PRINCIPAL NAME from the Terraform (never by
    # position: some READMEs lead with the role's group, not the user's)
    all_tf = "".join(t.read_text() for t in d.glob("*.tf"))
    um = re.search(rf'resource "aws_iam_user" "{plabel}"[^}}]*?name\s*=\s*"([^"]+)"', all_tf, re.S)
    user_name = um.group(1).replace("pl-${var.environment}-", "pl-prod-") if um else None
    if user_name is None:
        # principal is a role or name not found: fall back to first-key heuristic
        user_name = headers[0][1].group(2) or ""
    groups = []  # (line_index, grp, kind)
    role_group_seen = False
    user_group_seen = False
    for i, mm in headers:
        grp = "required" if "Required" in lines[i] else "helpful"
        pname = mm.group(2) or ""
        if pname == user_name:
            groups.append((i, grp, "user"))
            user_group_seen = True
        elif chain_role and pname == chain_role[0]:
            groups.append((i, grp, "role"))
            role_group_seen = True
        else:
            groups.append((i, grp, "other"))

    # per-(principal, group) bullet lists keyed by lowercase action
    existing = {}  # (kind, grp) -> {low: [bullet bodies]}
    for i, grp, kind in groups:
        if kind == "other":
            continue
        for j in range(i + 1, len(lines)):
            if HEADER_RE.match(lines[j].strip()):
                break
            bm = BULLET_RE.match(lines[j].strip())
            if bm:
                act, rest = bm.group(1), bm.group(2)
                existing.setdefault((kind, grp), {}).setdefault(act.lower(), []).append(f"`{act}`{rest}")

    yp = yaml_purposes(d)

    def desc_for(act):
        low = act.lower()
        return (yp.get(low) or PURPOSES.get(act) or PURPOSES.get(low)
                or next((v for k, v in PURPOSES.items() if k.lower() == low), None))

    def build_bullets(kind, grp, tf_actions, reuse_user=False):
        tf_lower = {a.lower() for a in tf_actions}
        own = existing.get((kind, grp), {})
        other = existing.get((kind, "helpful" if grp == "required" else "required"), {})
        if reuse_user:
            other = {**other, **existing.get(("user", grp), {})}
        out_lines, seen = [], set()

        for low, bodies in own.items():
            if low in tf_lower:
                for b in bodies:
                    out_lines.append(f"- {b.rstrip()}\n")
                seen.add(low)
        for act in sorted(tf_actions, key=str.lower):
            low = act.lower()
            if low in seen:
                continue
            desc = desc_for(act)
            if grp == "required":
                if low in other:
                    for b in other[low]:
                        out_lines.append(f"- {b.rstrip()}\n")
                        break
                elif desc:
                    out_lines.append(f"- `{act}` -- {desc}\n")
                else:
                    out_lines.append(f"- `{act}` -- required for the exploitation path\n")
            else:
                if low in other:
                    b = other[low][0]
                    dm = re.match(r"`([^`]+)`(?:\s+on\s+`[^`]+`)?(?:\s+--\s+(.+))?", b)
                    desc2 = dm.group(2) if dm and dm.group(2) else (desc or "support permission for discovery or execution")
                    out_lines.append(f"- `{act}` -- {desc2}\n")
                elif desc:
                    out_lines.append(f"- `{act}` -- {desc}\n")
                else:
                    out_lines.append(f"- `{act}` -- support permission for discovery or execution\n")
        return out_lines

    # rebuild in document order
    new_lines = []
    cursor = 0
    for i, grp, kind in groups:
        j = i + 1
        while j < len(lines) and not HEADER_RE.match(lines[j].strip()):
            j += 1
        new_lines.extend(lines[cursor:i])
        if kind == "other":
            new_lines.extend(lines[i:j])  # header + bullets verbatim
            cursor = j
            continue
        new_lines.append(lines[i])  # keep the header line
        tf_actions = grants[grp] if kind == "user" else chain_role[1][grp]
        bullets = build_bullets(kind, grp, tf_actions)
        if bullets:
            new_lines.extend(bullets)
        new_lines.append("\n")
        cursor = j

    # user principal missing a group for a granted bucket: append one
    for grp in ("required", "helpful"):
        if grants[grp] and not any(k == "user" and g == grp for _, g, k in groups):
            new_lines.append(f"**{grp.capitalize()}** (`{user_name}`):\n")
            bullets = build_bullets("user", grp, grants[grp])
            new_lines.extend(bullets or ["- *(see Terraform)*\n"])
            new_lines.append("\n")

    # chain scenario without an existing role group: append one
    if chain_role and not role_group_seen:
        role_name, role_grants = chain_role
        new_lines.append(f"**Required** (`{role_name}`):\n")
        bullets = build_bullets("role", "required", role_grants["required"], reuse_user=True)
        new_lines.extend(bullets or ["- *(see Terraform)*\n"])
        new_lines.append("\n")

    new_lines.extend(lines[cursor:])

    note_prefix = "" if section.lstrip().startswith(BASELINE_NOTE) else "\n" + BASELINE_NOTE + "\n"
    new_section = note_prefix + "".join(new_lines)
    if new_section != section:
        txt = txt[:sec_start] + new_section + txt[sec_end:]
        readme.write_text(txt)
        return True
    return None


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
            sec = re.search(r"### Starting Permissions\n(.*?)(?=\n## |\Z)", (d / "README.md").read_text(), re.S)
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
