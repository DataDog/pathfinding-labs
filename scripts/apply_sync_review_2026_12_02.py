#!/usr/bin/env python3
"""Apply the approved permissions-sync review decisions (2026-12-02 review).

Approved by Seth via PERMISSIONS-SYNC-REVIEW.md checkmarks + notes:

- A-class (17): yaml-declared helpful actions added to TF helpful statements.
- C-moves (8): actions verified in RequiredFor* statements moved to the
  HelpfulFor* statement of the same policy (TF side), documented in yaml.
- C21: lambda-006's GetCallerIdentity-only required statement removed.
- Blanket: s3:ListAllMyBuckets added to helpful for every bucket-dealing
  scenario (blind players must be able to discover the target bucket).

NOT applied (pushback pending): the sts:AssumeRole-in-required moves
(C19/C28/C30/C32/C34/C35) — those are attack-chain steps for the
user->starting_role scenarios (iam-001/004/005/009); moving them to helpful
would under-grant the path.
"""

import re
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import validate_permissions_sync as vps
import yaml

REPO = Path(__file__).resolve().parent.parent
AWS = REPO / "modules/scenarios/aws"

PURPOSES = {
    "s3:ListAllMyBuckets": "Discover S3 buckets in the account",
    "s3:ListBucket": "List objects in the target bucket",
    "ec2:DescribeInstances": "Discover EC2 instances",
    "ec2:DescribeInstanceAttribute": "Inspect instance attributes",
    "ec2:DescribeLaunchTemplates": "Discover launch templates",
    "ec2:DescribeLaunchTemplateVersions": "Inspect launch template versions",
    "ec2:CreateTags": "Tag resources created during the attack (support)",
    "autoscaling:SetDesiredCapacity": "Scale the target group to trigger the launch template (support)",
    "sagemaker:CreatePresignedNotebookInstanceUrl": "Generate a URL to access the notebook instance terminal",
    "ssm:TerminateSession": "End sessions created during the attack (cleanup support)",
    "ssm:ListCommandInvocations": "Retrieve command output",
    "iam:ListAccessKeys": "Inspect access keys on the target user",
    "iam:GetLoginProfile": "Check whether the target user has a login profile",
    "iam:GetUser": "View user details",
    "iam:ListUsers": "Discover users in the account",
    "iam:GetPolicyVersion": "Read policy document versions",
    "iam:ListPolicyVersions": "Enumerate policy versions",
    "iam:GetRolePolicy": "Read inline role policies",
    "iam:ListRolePolicies": "Enumerate inline role policies",
}
DEFAULT_PURPOSE = "Discovery/support permission (permissions sync review)"


def find_dir(basename):
    out = []
    for d in AWS.rglob(basename):
        if d.is_dir() and (d / "scenario.yaml").exists():
            if any(x in str(d) for x in vps.EXCLUDE_SUBSTR):
                continue
            out.append(d)
    return out


def principal_policy_block(txt, ptype, plabel):
    """The brace-balanced inline policy resource block for the principal."""
    ref = f"{ptype}.{plabel}.name"
    for m in re.finditer(rf'resource "aws_iam_(?:user|role)_policy" "[^"]+" \{{', txt):
        block = vps.hcl_block(txt, m.start())
        if ref in block:
            return m.start(), block
    return None, None


def add_to_helpful(txt, ptype, plabel, action):
    """Add action to the HelpfulFor* statement of the principal's policy.
    Returns (new_txt, how)."""
    pos, block = principal_policy_block(txt, ptype, plabel)
    if block is None:
        return txt, "no-principal-policy"
    hm = re.search(r'(Sid\s*=\s*"(?:Helpful[^"]*|LowPrivRecon)"[^\n]*\n(?:[^\n]*\n)*?\s*Action\s*=\s*\[\n)', block)
    if hm:
        inner_start = hm.end()  # position right after the '[\n' line
        # the current action list runs from inner_start to the next ']' line
        endlist = re.search(r'\]', block[inner_start:])
        this_list = block[inner_start:inner_start + (endlist.start() if endlist else 4000)]
        if f'"{action}"' in this_list:
            return txt, "already"
        indent = re.search(r'\n(\s+)"', after)
        sp = indent.group(1) if indent else "          "
        new_block = block[:inner_start] + f'{sp}"{action}",\n' + block[inner_start:]
        txt = txt[:pos] + new_block + txt[pos + len(block):]
        return txt, "added"
    return txt, "no-helpful-statement"


def remove_from_required(txt, ptype, plabel, action):
    """Remove action from every RequiredFor* statement of the principal's policy.
    Removes the statement entirely if it empties. Returns (new_txt, count)."""
    pos, block = principal_policy_block(txt, ptype, plabel)
    if block is None:
        return txt, 0
    n = 0
    # statement objects with a Required Sid containing the action
    for m in re.finditer(r'\{\s*Sid\s*=\s*"Required[^"]*"[^{}]*?\}', block, re.S):
        stmt = m.group(0)
        if f'"{action}"' not in stmt:
            continue
        n += 1
        acts = re.findall(r'"([^"]+)"', re.search(r'Action\s*=\s*\[[^\]]*\]', stmt, re.S).group(0))
        remaining = [a for a in acts if a != action]
        if not remaining:
            # remove the whole statement (plus preceding comma if any)
            start, end = m.start(), m.end()
            if block[start-1] == ",":
                start -= 1
            # also swallow a following comma
            while end < len(block) and block[end] in ", \t\n":
                if block[end] == ",":
                    end += 1
                    break
                end += 1
            block = block[:start] + block[end:]
        else:
            new_stmt = stmt.replace(f'"{action}",\n', '').replace(f',\n\s*"{action}"', '').replace(f'"{action}"', "")
            new_stmt = re.sub(r',(\s*\])', r'\1', new_stmt)
            block = block[:m.start()] + new_stmt + block[m.end():]
    txt = txt[:pos] + block + txt[pos + len(block):]
    return txt, n


def remove_gci_only_required(txt, ptype, plabel):
    """Remove any Required statement whose only action is sts:GetCallerIdentity."""
    pos, block = principal_policy_block(txt, ptype, plabel)
    if block is None:
        return txt, 0
    n = 0
    for m in re.finditer(r'\{\s*Sid\s*=\s*"Required[^"]*"[^{}]*?\}', block, re.S):
        stmt = m.group(0)
        acts = re.findall(r'"([^"]+)"', re.search(r'Action\s*=\s*\[[^\]]*\]', stmt, re.S).group(0))
        if acts == ["sts:GetCallerIdentity"]:
            start, end = m.start(), m.end()
            if block[start-1] == ",":
                start -= 1
            while end < len(block) and block[end] in ", \t\n":
                if block[end] == ",":
                    end += 1
                    break
                end += 1
            block = block[:start] + block[end:]
            n += 1
    txt = txt[:pos] + block + txt[pos + len(block):]
    return txt, n


def yaml_add_helpful(d, action, purpose):
    p = d / "scenario.yaml"
    txt = p.read_text()
    m = re.search(r'^\s+- permission: "[^"]+"\n\s+purpose: "[^"]*"\n(?=\S|\s+- |\n)', txt, re.M)
    # find last helpful permission entry: scan for the helpful: section
    hm = re.search(r'^  helpful:\n', txt, re.M)
    if not hm:
        return False
    # find last permission entry after helpful:
    entries = list(re.finditer(r'^(\s+)- permission: "([^"]+)"\n\s+purpose: "([^"]*)"\n', txt[hm.end():], re.M))
    if not entries:
        return False
    last = entries[-1]
    indent = last.group(1)
    insert_at = hm.end() + last.end()
    if action in {e.group(2) for e in entries}:
        return False
    txt = txt[:insert_at] + f'{indent}- permission: "{action}"\n{indent}  purpose: "{purpose}"\n' + txt[insert_at:]
    yaml.safe_load(txt)
    p.write_text(txt)
    return True


def scenario_dirs(basename):
    return find_dir(basename)


# ---------------------------------------------------------------- A-class
A_ITEMS = [
    ("iam-passrole+datapipeline-pipeline-to-bucket", ["s3:ListBucket"]),
    ("ec2-002-ec2-modifyinstanceattribute+stopinstances+startinstances", ["ec2:DescribeInstanceAttribute", "ec2:DescribeInstances"]),
    ("ec2-005-ec2-createlaunchtemplateversion+ec2-modifylaunchtemplate", ["ec2:DescribeInstances", "ec2:DescribeLaunchTemplates", "ec2:DescribeLaunchTemplateVersions"]),
    ("sagemaker-001-iam-passrole+sagemaker-createnotebookinstance", ["sagemaker:CreatePresignedNotebookInstanceUrl"]),
    ("ec2instanceconnect-003-ec2-instance-connect-sendsshpublickey", ["s3:ListBucket"]),
    ("iam-003-iam-deleteaccesskey+createaccesskey", ["iam:ListAccessKeys"]),
    ("iam-006-iam-updateloginprofile", ["iam:GetLoginProfile", "iam:GetUser", "iam:ListUsers"]),
    ("ssm-001-ssm-startsession", ["s3:ListBucket"]),
    ("iam-001-iam-createpolicyversion", ["iam:GetPolicyVersion", "iam:ListPolicyVersions"]),
    ("iam-005-iam-putrolepolicy", ["s3:ListBucket"]),
    ("iam-009-iam-attachrolepolicy", ["s3:ListBucket"]),
]

# ---------------------------------------------------------------- C-moves
C_MOVES = [
    ("ec2-001-iam-passrole+ec2-runinstances", ["ec2:CreateTags"]),
    ("ec2-002-ec2-modifyinstanceattribute+stopinstances+startinstances", ["ec2:DescribeInstances"]),
    ("ec2-005-ec2-createlaunchtemplateversion+ec2-modifylaunchtemplate", ["autoscaling:SetDesiredCapacity", "ec2:DescribeLaunchTemplateVersions"]),
    ("sagemaker-001-iam-passrole+sagemaker-createnotebookinstance", ["sagemaker:CreatePresignedNotebookInstanceUrl"]),
    ("ssm-001-ssm-startsession", ["ssm:TerminateSession"]),
    ("ssm-002-ssm-sendcommand", ["ssm:ListCommandInvocations"]),
    ("iam-003-iam-deleteaccesskey+createaccesskey", ["iam:ListAccessKeys"]),
]

applied, notes = [], []

for basename, actions in A_ITEMS:
    for d in scenario_dirs(basename):
        ptype, plabel = vps.starting_principal(d)
        if not ptype:
            continue
        for tf in d.glob("*.tf"):
            txt = tf.read_text()
            changed = False
            for act in actions:
                ytxt = (d / "scenario.yaml").read_text()
                if f'"{act}"' not in ytxt:
                    continue  # this variant doesn't declare it
                new, how = add_to_helpful(txt, ptype, plabel, act)
                if how == "added":
                    txt = new; changed = True
                    applied.append(f"A: {d.name}({d.parent.name}): +{act} helpful")
                elif how == "no-helpful-statement":
                    notes.append(f"NEEDS-HELPFUL-STMT: {d.name}({d.parent.name}): {act}")
                elif how == "no-principal-policy":
                    notes.append(f"NO-PRINCIPAL-POLICY: {d.name}({d.parent.name})")
            if changed:
                tf.write_text(txt)

for basename, actions in C_MOVES:
    for d in scenario_dirs(basename):
        ptype, plabel = vps.starting_principal(d)
        if not ptype:
            continue
        for tf in d.glob("*.tf"):
            txt = tf.read_text()
            changed = False
            for act in actions:
                new, n = remove_from_required(txt, ptype, plabel, act)
                if n:
                    txt = new
                    new, how = add_to_helpful(txt, ptype, plabel, act)
                    if how in ("added", "already"):
                        txt = new
                        changed = True
                        applied.append(f"C-move: {d.name}({d.parent.name}): {act} required->helpful")
                        yaml_add_helpful(d, act, PURPOSES.get(act, DEFAULT_PURPOSE))
                    elif how in ("no-helpful-statement", "no-principal-policy"):
                        notes.append(f"MOVE-NEEDS-HELPFUL: {d.name}({d.parent.name}): {act} (how={how})")
                        # revert the required removal to be safe
                        txt = tf.read_text()
                        continue
            if changed:
                tf.write_text(txt)

# ---------------------------------------------------------------- C21
for d in scenario_dirs("lambda-006-iam-passrole+lambda-createfunction+lambda-addpermission"):
    ptype, plabel = vps.starting_principal(d)
    if not ptype:
        continue
    for tf in d.glob("*.tf"):
        txt = tf.read_text()
        new, n = remove_gci_only_required(txt, ptype, plabel)
        if n:
            tf.write_text(new)
            applied.append(f"C21: {d.name}({d.parent.name}): removed GetCallerIdentity-only required statement")

# ---------------------------------------------------------------- ListAllMyBuckets blanket
for d in sorted(AWS.rglob("scenario.yaml")):
    s = d.parent
    if any(x in str(s) for x in vps.EXCLUDE_SUBSTR):
        continue
    txt = "".join(t.read_text() for t in s.glob("*.tf"))
    if not (re.search(r'resource "aws_s3_bucket"', txt) or re.search(r'"s3:', txt)):
        continue
    if '"s3:ListAllMyBuckets"' in txt:
        continue
    ptype, plabel = vps.starting_principal(s)
    if not ptype:
        continue
    for tf in s.glob("*.tf"):
        t = tf.read_text()
        new, how = add_to_helpful(t, ptype, plabel, "s3:ListAllMyBuckets")
        if how == "added":
            tf.write_text(new)
            yaml_add_helpful(s, "s3:ListAllMyBuckets", PURPOSES["s3:ListAllMyBuckets"])
            applied.append(f"bucket: {s.name}({s.parent.name}): +s3:ListAllMyBuckets")
            break
        elif how == "no-helpful-statement":
            notes.append(f"bucket-NEEDS-HELPFUL-STMT: {s.name}({s.parent.name})")
            break
        # no-principal-policy: try the next tf file

print(f"applied: {len(applied)}")
for a in applied:
    print("  ", a)
print(f"notes/needs-attention: {len(notes)}")
for nn in notes:
    print("  !", nn)
