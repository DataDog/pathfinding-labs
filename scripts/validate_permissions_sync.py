#!/usr/bin/env python3
"""
Permissions sync validator: scenario.yaml ↔ Terraform ↔ pathfinding.cloud.

Report-only (v1). The trust rules (agreed with Seth, recorded in
../../REALISTIC-LAB-TESTING-PLAN.md):

- Terraform is ground truth for REQUIRED permissions (scenario.yaml was the
  hypothesis; the permission-reduction process decided reality). On
  required-drift, the fix direction is always yaml <- TF. Nothing is ever
  added to required in Terraform automatically.
- Helpful additions are only ever auto-fix candidates when they are read-only
  list/get/describe actions. Mutating actions in a helpful bucket are flagged
  for review, never auto-added.
- pathfinding.cloud is consulted on every discrepancy: agreement with TF is
  decisive; agreement with yaml suggests a possible TF regression.
- File dates break ties: main.tf newer than scenario.yaml -> TF wins.

Checks per AWS scenario:
  1. Starting principal's effective Terraform grants (inline user/role policies
     + scenario-owned managed policies attached to the principal; the
     pl-recon-baseline attachment is environment infra and excluded), bucketed
     into required/helpful by Sid convention (RequiredFor* / HelpfulFor* /
     LowPrivRecon).
  2. scenario.yaml permissions.required / permissions.helpful.
  3. Both directions compared per bucket; mutating helpful actions flagged;
     unclassifiable statements (no recognized Sid) reported.
  4. pathfinding.cloud path YAML (same cloud id) required/helpful compared.
  5. TF vs scenario.yaml mtime.

Usage: python3 validate_permissions_sync.py [scenario-dir-glob ...]
Exit code 1 if any drift found (CI-ready).
"""

import re
import sys
import time
from pathlib import Path

import yaml

REPO = Path(__file__).resolve().parent.parent
SCENARIOS = REPO / "modules" / "scenarios" / "aws"
CLOUD = REPO.parent / "pathfinding.cloud" / "data" / "paths" / "aws"

READONLY_VERBS = ("get", "list", "describe", "batchget", "search", "head", "view", "simulate")


def norm(action):
    return action.strip().lower()


def is_readonly(action):
    verb = norm(action).split(":", 1)[-1].split("*")[0]
    return any(verb.startswith(v) for v in READONLY_VERBS)


def starting_principal(d):
    """(resource_type, resource_label) for the starting principal, or None."""
    try:
        meta = yaml.safe_load(d.joinpath("scenario.yaml").read_text())
    except Exception:
        return None, None
    reqs = (meta.get("permissions") or {}).get("required") or []
    declared = reqs[0].get("principal") if reqs else None
    if declared and "{" not in str(declared):
        wanted = str(declared)
        wanted_exp = wanted.replace("pl-prod-", "pl-${var.environment}-")
        for tf in d.glob("*.tf"):
            txt = tf.read_text()
            for m in re.finditer(
                r'resource "(aws_iam_user|aws_iam_role)" "([^"]+)"[^}]*?name\s*=\s*"([^"]+)"', txt, re.S
            ):
                rtype, label, rname = m.groups()
                if rname in (wanted, wanted_exp):
                    return rtype, label
    for label, rtype in (("starting_user", "aws_iam_user"), ("starting_role", "aws_iam_role")):
        for tf in d.glob("*.tf"):
            if re.search(rf'resource "{rtype}" "{label}"\s*\{{', tf.read_text()):
                return rtype, label
    return None, None


def statements_of(policy_doc):
    """Extract (sid, [actions]) from an HCL jsonencode policy body."""
    out = []
    for sm in re.finditer(r"Sid\s*=\s*\"([^\"]*)\"", policy_doc):
        sid = sm.group(1)
        chunk = policy_doc[sm.start():sm.start() + 2500]
        am = re.search(r"Action\s*=\s*(\[[^\]]*\]|\"[^\"]*\")", chunk, re.S)
        actions = []
        if am:
            actions = [a for a in re.findall(r"\"([^\"]+)\"", am.group(1))]
        out.append((sid, actions))
    if not out:
        # statements without Sids: grab every Action list
        for am in re.finditer(r"Action\s*=\s*(\[[^\]]*\]|\"[^\"]*\")", policy_doc, re.S):
            out.append(("<no-sid>", [a for a in re.findall(r"\"([^\"]+)\"", am.group(1))]))
    return out


def hcl_block(txt, start):
    """Brace-balanced HCL block text starting at index `start` (a `resource ... {` line)."""
    depth = 0
    i = start
    n = len(txt)
    while i < n:
        c = txt[i]
        if c == '"':
            # skip string literals so braces inside them don't count
            i += 1
            while i < n and txt[i] != '"':
                if txt[i] == "\\":
                    i += 1
                i += 1
        elif c == "{":
            depth += 1
        elif c == "}":
            depth -= 1
            if depth == 0:
                return txt[start:i + 1]
        i += 1
    return txt[start:]


def resource_blocks(txt, rtype_glob):
    """Yield brace-balanced blocks for `resource "<rtype_glob>" "name" { ... }`."""
    for m in re.finditer(rf'resource "{rtype_glob}" "[^"]+" \{{', txt):
        yield hcl_block(txt, m.start())


def principal_policy_blocks(txt, ptype, plabel):
    """ALL brace-balanced inline policy resource blocks for the principal."""
    refs = (f"{ptype}.{plabel}.name", f"{ptype}.{plabel}.id", f"{ptype}.{plabel}.arn")
    out = []
    for m in re.finditer(rf'resource "aws_iam_(?:user|role)_policy" "[^"]+" \{{', txt):
        block = hcl_block(txt, m.start())
        if any(r in block for r in refs):
            out.append(block)
    return out


def principal_policy_block(txt, ptype, plabel):
    """The FIRST brace-balanced inline policy resource block for the principal
    (kept for compatibility; prefer principal_policy_blocks)."""
    blocks = principal_policy_blocks(txt, ptype, plabel)
    return (blocks[0], blocks[0]) if blocks else (None, None)


def tf_grants(d, principal_type, principal_label):
    """Principal-scoped grants: {required: set, helpful: set, unclassified: set} + TF mtime."""
    ref = f"{principal_type}.{principal_label}.name"
    req, hel, unc = set(), set(), set()
    tf_mtime = 0
    for tf in d.glob("*.tf"):
        txt = tf.read_text()
        touched = False

        # inline policies whose user/role is the starting principal (ALL of them)
        for block in principal_policy_blocks(txt, principal_type, principal_label):
            touched = True
            for sid, actions in statements_of(block):
                s = sid.lower()
                for a in actions:
                    if "required" in s:
                        req.add(norm(a))
                    elif "helpful" in s or s == "lowprivrecon":
                        hel.add(norm(a))
                    else:
                        unc.add(norm(a))

        # scenario-owned managed policies attached to the starting principal
        policies = {}
        for block in resource_blocks(txt, r"aws_iam_policy"):
            m = re.search(r'resource "aws_iam_policy" "([^"]+)"', block)
            policies[m.group(1)] = statements_of(block)
        for block in resource_blocks(txt, r"aws_iam_(?:policy_attachment|role_policy_attachment|user_policy_attachment)"):
            if "recon_baseline" in block:
                continue
            if not any(r in block for r in (ref, ref[:-5] + ".id", ref[:-5] + ".arn")):
                continue
            pm = re.search(r'policy_arn\s*=\s*aws_iam_policy\.([A-Za-z0-9_\-]+)\.arn', block)
            if pm and pm.group(1) in policies:
                touched = True
                for sid, actions in policies[pm.group(1)]:
                    s = sid.lower()
                    for a in actions:
                        if "required" in s:
                            req.add(norm(a))
                        elif "helpful" in s or s == "lowprivrecon":
                            hel.add(norm(a))
                        else:
                            unc.add(norm(a))
        if touched:
            tf_mtime = max(tf_mtime, tf.stat().st_mtime)
    return {"required": req, "helpful": hel, "unclassified": unc}, tf_mtime


def yaml_perms(d):
    try:
        meta = yaml.safe_load(d.joinpath("scenario.yaml").read_text())
    except Exception:
        return {}, 0
    perms = meta.get("permissions") or {}
    out = {}
    for bucket in ("required", "helpful"):
        acts = set()
        for entry in perms.get(bucket) or []:
            for p in entry.get("permissions") or []:
                if p.get("permission"):
                    acts.add(norm(p["permission"]))
        out[bucket] = acts
    return out, d.joinpath("scenario.yaml").stat().st_mtime


def cloud_perms(cloud_id):
    if not cloud_id:
        return None
    service = cloud_id.split("-")[0]
    f = CLOUD / service / f"{cloud_id}.yaml"
    if not f.exists():
        return None
    try:
        meta = yaml.safe_load(f.read_text())
    except Exception:
        return None
    perms = meta.get("permissions") or {}
    out = {}
    for bucket in ("required", "helpful"):
        out[bucket] = {norm(p["permission"]) for p in (perms.get(bucket) or []) if p.get("permission")}
    return out


EXCLUDE_SUBSTR = ("/ctf/", "tool-testing", "attack-simulation")  # per Seth: keep excluded


def main():
    filters = sys.argv[1:]
    drift = 0
    skipped = 0
    reports = []
    for sy in sorted(SCENARIOS.rglob("scenario.yaml")):
        d = sy.parent
        if any(x in str(d) for x in EXCLUDE_SUBSTR):
            continue
        if filters and not any(f in str(d) for f in filters):
            continue
        ptype, plabel = starting_principal(d)
        if not ptype:
            skipped += 1
            continue
        try:
            grants, tf_mtime = tf_grants(d, ptype, plabel)
            yperms, yaml_mtime = yaml_perms(d)
        except Exception as e:
            reports.append(f"ERROR parsing {d.name}: {e}")
            drift += 1
            continue
        if not grants["required"] and not grants["helpful"]:
            skipped += 1
            continue

        meta = yaml.safe_load(sy.read_text())
        cloud = cloud_perms(meta.get("pathfinding-cloud-id"))
        tf_newer = tf_mtime > yaml_mtime
        findings = []

        for bucket in ("required", "helpful"):
            tf_set, y_set = grants[bucket], yperms.get(bucket, set())
            missing_tf = y_set - tf_set
            missing_yaml = tf_set - y_set
            for a in sorted(missing_tf):
                src = "TF (dates favor TF)" if tf_newer else "yaml"
                findings.append(f"    yaml {bucket} not granted in TF: {a}  -> yaml is {src if bucket=='required' else 'declaration'}; "
                                + ("fix yaml <- TF" if bucket == "required" and tf_newer else "review"))
            for a in sorted(missing_yaml):
                findings.append(f"    TF {bucket} not declared in yaml: {a}  -> update yaml{' (TF newer)' if tf_newer else ''}")
            if bucket == "helpful":
                for a in sorted(tf_set | y_set):
                    if not is_readonly(a):
                        findings.append(f"    REVIEW: mutating action in helpful: {a}")
        for a in sorted(grants["unclassified"]):
            findings.append(f"    unclassified statement (no Required/Helpful Sid): {a}")

        if cloud:
            cloud_req = cloud.get("required", set())
            yaml_req = yperms.get("required", set())
            only_cloud = cloud_req - yaml_req - grants["required"]
            only_tf = grants["required"] - cloud_req
            if only_cloud:
                findings.append(f"    pathfinding.cloud requires but neither yaml nor TF grants: {sorted(only_cloud)}")
            if cloud_req and grants["required"] and only_tf:
                findings.append(f"    TF requires more than pathfinding.cloud declares: {sorted(only_tf)} (reduction-process additions?)")

        if findings:
            drift += 1
            reports.append(f"  {d.name}" + ("  [TF newer than yaml]" if tf_newer else ""))
            reports.extend(findings)

    print(f"scenarios with findings: {drift} | skipped (no principal/grants): {skipped}")
    print("\n".join(reports))
    sys.exit(1 if drift else 0)


if __name__ == "__main__":
    main()
