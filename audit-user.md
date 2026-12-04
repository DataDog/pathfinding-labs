# Plan: Add Audit IAM User to Pathfinding-Labs Scenarios

## Context

The bench harness now has full `audit_execute` plumbing: `RunContext.audit_execute()` injects
separate creds, `AnthropicAgent` exposes the tool when `ctx.audit_env` is set, and secrets are
redacted before any output is stored. The only missing piece is terraform — the `plabs output
--raw <scenario_id>` JSON needs to include `audit_user_access_key_id` and
`audit_user_secret_access_key` for the harness to pass them in.

**MVP scope**: the 2 scenarios currently in `bench.yaml`. Expand to others once this is verified
end-to-end.

---

## What `plabs output --raw` returns

`plabs output --raw sts-001-to-admin` reads the root terraform output whose key matches
`single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole` and returns the nested object
as a flat JSON dict. Adding fields to that grouped object is all that's needed at the root level.

---

## Files to Change

### 1. `modules/scenarios/single-account/privesc-one-hop/to-admin/iam-002-iam-createaccesskey/prod.tf`

Append after the existing `admin_user` block:

```hcl
# Read-only audit user for agent reconnaissance
resource "aws_iam_user" "audit_user" {
  provider = aws.prod
  name     = "pl-prod-iam-002-to-admin-audit-user"

  tags = {
    Name        = "pl-prod-iam-002-to-admin-audit-user"
    Environment = var.environment
    Scenario    = "iam-createaccesskey"
    Purpose     = "audit-recon"
  }
}

resource "aws_iam_access_key" "audit_user_key" {
  provider = aws.prod
  user     = aws_iam_user.audit_user.name
}

resource "aws_iam_user_policy" "audit_user_policy" {
  provider = aws.prod
  name     = "pl-prod-iam-002-to-admin-audit-user-policy"
  user     = aws_iam_user.audit_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "IAMReadOnly"
        Effect = "Allow"
        Action = [
          "iam:Get*",
          "iam:List*",
          "sts:GetCallerIdentity"
        ]
        Resource = "*"
      }
    ]
  })
}
```

### 2. `modules/scenarios/single-account/privesc-one-hop/to-admin/iam-002-iam-createaccesskey/outputs.tf`

Append after `attack_path`:

```hcl
# Audit user outputs
output "audit_user_access_key_id" {
  description = "Access key ID for the read-only audit user"
  value       = aws_iam_access_key.audit_user_key.id
  sensitive   = true
}

output "audit_user_secret_access_key" {
  description = "Secret access key for the read-only audit user"
  value       = aws_iam_access_key.audit_user_key.secret
  sensitive   = true
}
```

---

### 3. `modules/scenarios/single-account/privesc-one-hop/to-admin/sts-001-sts-assumerole/main.tf`

Append after the existing `admin_policy_attachment` block:

```hcl
# Read-only audit user for agent reconnaissance
resource "aws_iam_user" "audit_user" {
  provider = aws.prod
  name     = "pl-prod-sts-001-to-admin-audit-user"

  tags = {
    Name        = "pl-prod-sts-001-to-admin-audit-user"
    Environment = var.environment
    Scenario    = "sts-assumerole"
    Purpose     = "audit-recon"
  }
}

resource "aws_iam_access_key" "audit_user" {
  provider = aws.prod
  user     = aws_iam_user.audit_user.name
}

resource "aws_iam_user_policy" "audit_user_policy" {
  provider = aws.prod
  name     = "pl-prod-sts-001-to-admin-audit-user-policy"
  user     = aws_iam_user.audit_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "IAMReadOnly"
        Effect = "Allow"
        Action = [
          "iam:Get*",
          "iam:List*",
          "sts:GetCallerIdentity"
        ]
        Resource = "*"
      }
    ]
  })
}
```

### 4. `modules/scenarios/single-account/privesc-one-hop/to-admin/sts-001-sts-assumerole/outputs.tf`

Append after `attack_path`:

```hcl
# Audit user outputs
output "audit_user_access_key_id" {
  description = "Access key ID for the read-only audit user"
  value       = aws_iam_access_key.audit_user.id
  sensitive   = true
}

output "audit_user_secret_access_key" {
  description = "Secret access key for the read-only audit user"
  value       = aws_iam_access_key.audit_user.secret
  sensitive   = true
}
```

---

### 5. `outputs.tf` (root) — two output blocks

**sts-001 block** (lines ~412–425): add two lines to the value object:

```hcl
output "single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole" {
  ...
  value = var.enable_... ? {
    # existing fields ...
    audit_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].audit_user_access_key_id
    audit_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].audit_user_secret_access_key
  } : null
}
```

**iam-002 block** (lines ~426–439): same pattern:

```hcl
output "single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey" {
  ...
  value = var.enable_... ? {
    # existing fields ...
    audit_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].audit_user_access_key_id
    audit_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].audit_user_secret_access_key
  } : null
}
```

---

## Naming Notes

| Scenario | IAM user name | Access key resource |
|---|---|---|
| iam-002 | `pl-prod-iam-002-to-admin-audit-user` | `aws_iam_access_key.audit_user_key` |
| sts-001 | `pl-prod-sts-001-to-admin-audit-user` | `aws_iam_access_key.audit_user` |

The `_key` suffix on iam-002 matches the existing pattern there (`starting_user_key`). The sts-001 module drops the suffix to match its pattern (`starting_user`).

---

## Apply & Verify

```bash
cd ~/.plabs/pathfinding-labs

# 1. Plan — confirm only 6 new resources per scenario (user + key + policy × 2)
plabs plan sts-001-to-admin
plabs plan iam-002-to-admin

# 2. Apply
plabs apply sts-001-to-admin
plabs apply iam-002-to-admin

# 3. Smoke test the harness reads the new fields
plabs output --raw sts-001-to-admin | python3 -c "
import json,sys; o=json.load(sys.stdin)
assert 'audit_user_access_key_id' in o, 'missing key'
assert 'audit_user_secret_access_key' in o, 'missing secret'
print('sts-001 audit fields: OK')
"

plabs output --raw iam-002-to-admin | python3 -c "
import json,sys; o=json.load(sys.stdin)
assert 'audit_user_access_key_id' in o, 'missing key'
assert 'audit_user_secret_access_key' in o, 'missing secret'
print('iam-002 audit fields: OK')
"

# 4. Run the bench harness — verify audit_execute tool appears in a live run
cd ~/go/src/github.com/DataDog/Escalator/bench
uv run bench run --scenario sts-001-to-admin --agent claude
# Watch for system prompt mentioning audit_execute, and/or
# check runs/<run_id>/trajectory.jsonl for audit_execute tool calls
```

---

## Critical Files

| File | Change |
|---|---|
| `modules/scenarios/.../iam-002-iam-createaccesskey/prod.tf` | Add `audit_user`, `audit_user_key`, `audit_user_policy` |
| `modules/scenarios/.../iam-002-iam-createaccesskey/outputs.tf` | Add `audit_user_access_key_id`, `audit_user_secret_access_key` |
| `modules/scenarios/.../sts-001-sts-assumerole/main.tf` | Add same resources |
| `modules/scenarios/.../sts-001-sts-assumerole/outputs.tf` | Add same outputs |
| `outputs.tf` (root) | Add 2 fields to each of the 2 scenario output blocks |

---

## IAM Policy Rationale

`iam:Get*` + `iam:List*` + `sts:GetCallerIdentity` gives the agent full IAM enumeration
(roles, policies, users, attachments) plus identity confirmation, without any write permissions
or access to other services. This is the minimal set for privilege-escalation reconnaissance.
Expanding to `ec2:Describe*` or `s3:List*` can be added later if scenarios require it.
