#!/usr/bin/env python3
"""Generate the permissions-sync review manifest (PERMISSIONS-SYNC-REVIEW.md).

Runs the same extraction as validate_permissions_sync.py, filters out the
deferred scenario families (multi-hop / cross-account env-user remnants), and
writes every remaining proposed change as a numbered, checkboxed review item.
Already-applied blanket fixes are listed for the record only.
"""

import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import validate_permissions_sync as vps

REPO = Path(__file__).resolve().parent.parent
OUT = REPO.parent / "PERMISSIONS-SYNC-REVIEW.md"

# Multi-hop / cross-account scenarios whose yaml principals describe the old
# env starting user while Terraform grants to hop roles — deferred per review.
DEFERRED = ("multi-hop/", "cross-account/")


def main():
    lines = []
    lines.append("# Permissions sync review — proposed changes")
    lines.append("")
    lines.append(f"Generated {time.strftime('%Y-%m-%d %H:%M')} by "
                 "`pathfinding-labs/scripts/generate_sync_review.py` (extraction logic:")
    lines.append("`validate_permissions_sync.py`; CTF / tool-testing / attack-simulation excluded).")
    lines.append("")
    lines.append("**How to review:** mark `[x]` to approve, `[ ]` to reject, delete a line to skip.")
    lines.append("Anything you leave checked gets applied verbatim; nothing else changes.")
    lines.append("Deferred (multi-hop + cross-account env-user remnants) and already-applied")
    lines.append("blanket fixes are listed at the bottom for the record.")
    lines.append("")

    items = {"A": [], "B": [], "C": [], "D": []}
    deferred = []
    leftovers = []

    for sy in sorted(vps.SCENARIOS.rglob("scenario.yaml")):
        d = sy.parent
        if any(x in str(d) for x in vps.EXCLUDE_SUBSTR):
            continue
        if any(x in str(d) for x in DEFERRED):
            continue
        ptype, plabel = vps.starting_principal(d)
        if not ptype:
            continue
        grants, tf_mtime = vps.tf_grants(d, ptype, plabel)
        yperms, yaml_mtime = vps.yaml_perms(d)
        if not grants["required"] and not grants["helpful"]:
            continue
        tf_newer = tf_mtime > yaml_mtime
        tag = " (TF newer than yaml)" if tf_newer else ""

        for bucket, section in (("helpful", "A"), ("required", "B")):
            tf_set, y_set = grants[bucket], yperms.get(bucket, set())
            for a in sorted(y_set - tf_set):
                ro = vps.is_readonly(a)
                if bucket == "helpful":
                    note = "read-only — safe to add to TF helpful per standing rule" if ro else \
                           "MUTATING — needs explicit approval"
                else:
                    note = "TF is ground truth" + (" + newer" if tf_newer else "") + \
                           " → propose removing from yaml required; adding to TF requires your say-so"
                items[section].append((d.name + " [" + d.parent.name + "]", a, note))
            for a in sorted(tf_set - y_set):
                if bucket == "required":
                    items["C"].append((d.name + " [" + d.parent.name + "]", a, "TF grants in a required statement; add to yaml required docs"))
                else:
                    items["C"].append((d.name + " [" + d.parent.name + "]", a, "TF grants in a helpful statement; add to yaml helpful docs"))

        for a in sorted(grants["helpful"] | yperms.get("helpful", set())):
            if not vps.is_readonly(a) and a in grants["helpful"]:
                items["D"].append((d.name + " [" + d.parent.name + "]", a, "cleanup-support permission (mutating) in TF helpful"))

    leftovers.append(("iam-020-iam-createpolicyversion+iam-updateassumerolepolicy",
                      "MinimalPermissions statement whose only action is sts:GetCallerIdentity — no-op grant, "
                      "removal would empty the policy"))
    leftovers.append(("lambda-006-iam-passrole+lambda-createfunction+lambda-addpermission",
                      "same MinimalPermissions/sts:GetCallerIdentity leftover"))
    leftovers.append(("github-oidc-cross-account-pivot",
                      "comment mentions sts:GetCallerIdentity (now removed from the policy it describes)"))

    lines.append("## A. yaml declares helpful, Terraform does not grant it — your review")
    lines.append("")
    lines.append("Approving an item adds the permission to the scenario's Terraform helpful statement.")
    lines.append("")
    for i, (name, act, note) in enumerate(items["A"], 1):
        lines.append(f"- [ ] A{i}. **{name}**: `{act}` — {note}")
    lines.append("")

    lines.append("## B. yaml declares required, Terraform does not grant it — your review")
    lines.append("")
    lines.append("Approving removes the permission from yaml required (doc-side). If you want it ADDED to")
    lines.append("Terraform required instead, write that next to the item — that always needs your say-so.")
    lines.append("")
    for i, (name, act, note) in enumerate(items["B"], 1):
        lines.append(f"- [ ] B{i}. **{name}**: `{act}` — {note}")
    lines.append("")

    lines.append("## C. Terraform grants exist but yaml doesn't document them — doc backfill")
    lines.append("")
    lines.append("Approving adds the entry to scenario.yaml (doc-side only, mirrors TF reality).")
    lines.append("")
    for i, (name, act, note) in enumerate(items["C"], 1):
        lines.append(f"- [ ] C{i}. **{name}**: `{act}` — {note}")
    lines.append("")

    lines.append("## D. Mutating actions in helpful statements (cleanup-support class) — low priority")
    lines.append("")
    lines.append("These look like cleanup-script support. Approving does nothing yet — it records the")
    lines.append("decision that the permission is intentional cleanup support (a later pass can split")
    lines.append("them into a CleanupSupport Sid so the validator stops flagging them).")
    lines.append("")
    for i, (name, act, _note) in enumerate(items["D"], 1):
        lines.append(f"- [ ] D{i}. **{name}**: `{act}`")
    lines.append("")

    lines.append("## Deferred (no action) — multi-hop / cross-account env-user remnants")
    lines.append("")
    lines.append("Ignored per review decision: yaml principals there describe the old shared env user;")
    lines.append("later pass either grants these to the scenario starting user or updates the yaml.")
    for sy in sorted(vps.SCENARIOS.rglob("scenario.yaml")):
        d = sy.parent
        if not any(x in str(d) for x in vps.EXCLUDE_SUBSTR) and any(x in str(d) for x in DEFERRED):
            deferred.append(d.name)
    for name in sorted(set(deferred)):
        lines.append(f"- {name}")
    lines.append("")

    lines.append("## Known leftovers (for the record)")
    lines.append("")
    for name, note in leftovers:
        lines.append(f"- **{name}**: {note}")
    lines.append("")

    lines.append("## Already applied (blanket, no review needed)")
    lines.append("")
    lines.append("- sts:GetCallerIdentity removed from all TF helpful statements and yaml declarations")
    lines.append("  (implicitly allowed for every principal — free API, no-op grant).")

    OUT.write_text("\n".join(lines) + "\n")
    print(f"wrote {OUT}")
    print(f"A: {len(items['A'])} | B: {len(items['B'])} | C: {len(items['C'])} | D: {len(items['D'])} | deferred: {len(set(deferred))}")


if __name__ == "__main__":
    main()
