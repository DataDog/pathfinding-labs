# IAM Managed Role Policy Attachment to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** self-escalation
* **Path Type:** self-escalation
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Self-modification via iam:AttachRolePolicy
* **Terraform Variable:** `enable_single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy`
* **Schema Version:** 4.9.0
* **Pathfinding.cloud ID:** iam-009
* **CTF Flag Location:** ssm-parameter
* **MITRE Tactics:** TA0004 - Privilege Escalation, TA0003 - Persistence
* **MITRE Techniques:** T1098 - Account Manipulation, T1098.001 - Additional Cloud Credentials

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-iam-009-to-admin-starting-user` IAM user to effective administrator access by assuming the `pl-prod-iam-009-to-admin-starting-role` role and using `iam:AttachRolePolicy` to attach the AWS-managed `AdministratorAccess` policy to that role itself.

- **Start:** `arn:aws:iam::{account_id}:user/pl-prod-iam-009-to-admin-starting-user`
- **Destination resource:** `arn:aws:iam::aws:policy/AdministratorAccess` (attached to `arn:aws:iam::{account_id}:role/pl-prod-iam-009-to-admin-starting-role`)

### Starting Permissions

*Every starting principal also carries the `pl-recon-baseline` situational-awareness policy (read-only IAM enumeration) so a blind player can discover attack paths.*

**Required** (`pl-prod-iam-009-to-admin-starting-user`):
- `sts:AssumeRole` -- required for the exploitation path

**Helpful** (`pl-prod-iam-009-to-admin-starting-user`):
- `iam:ListAttachedRolePolicies` -- list managed policies currently attached to the role
- `iam:ListPolicies` -- discover available managed policies to attach
- `iam:GetUser` -- view user details

**Required** (`pl-prod-iam-009-to-admin-starting-role`):
- `iam:AttachRolePolicy` on `arn:aws:iam::*:role/pl-prod-iam-009-to-admin-starting-role` -- allows the role to attach managed policies to itself

## Self-hosted Lab Setup

### Prerequisites

1. Install the `plabs` CLI:
   ```bash
   brew tap DataDog/pathfinding-labs https://github.com/DataDog/pathfinding-labs
   brew install DataDog/pathfinding-labs/plabs
   ```
   Or with Go 1.25+ installed:
   ```bash
   go install github.com/DataDog/pathfinding-labs/cmd/plabs@latest
   ```
2. Configure your AWS profiles in `~/.plabs/plabs.yaml` (or run `plabs init` if you haven't already)

### Deploy with plabs non-interactive

```bash
plabs enable iam-009-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `iam-009-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| ARN | Purpose |
| -- | -- |
| `arn:aws:iam::{account_id}:user/pl-prod-iam-009-to-admin-starting-user` | Scenario-specific starting user with AssumeRole permission |
| `arn:aws:iam::{account_id}:role/pl-prod-iam-009-to-admin-starting-role` | Starting role with policy attachment capability |
| `arn:aws:iam::{account_id}:policy/pl-prod-iam-009-to-admin-policy` | Allows `iam:AttachRolePolicy` on the role itself |
| `arn:aws:ssm:{region}:{account_id}:parameter/pathfinding-labs/flags/iam-009-to-admin` | CTF flag stored in SSM Parameter Store |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script will:
1. Retrieve starting user credentials from Terraform outputs
2. Verify identity as `pl-prod-iam-009-to-admin-starting-user`
3. Assume the `pl-prod-iam-009-to-admin-starting-role` role
4. Confirm limited permissions on the role before escalation
5. Attach the `AdministratorAccess` managed policy to the role using `iam:AttachRolePolicy`
6. Wait for policy propagation and verify administrator access is achieved
7. Re-assume the role to obtain a fresh session reflecting the newly attached policy, then capture the CTF flag from SSM Parameter Store (`/pathfinding-labs/flags/iam-009-to-admin`)

#### Resources Created by Attack Script

- `AdministratorAccess` managed policy attached to `pl-prod-iam-009-to-admin-starting-role`

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo iam-009-iam-attachrolepolicy
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `iam-009-to-admin` in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup iam-009-iam-attachrolepolicy
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `iam-009-to-admin` in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable iam-009-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `iam-009-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- IAM role `pl-prod-iam-009-to-admin-starting-role` has `iam:AttachRolePolicy` permission scoped to itself, enabling self-escalation
- Role can attach the AWS-managed `AdministratorAccess` policy to itself without any additional approval
- No SCP or permission boundary prevents the role from attaching high-privilege managed policies

#### Prevention Recommendations

- Avoid granting `iam:AttachRolePolicy` permissions on roles
- If required, use resource-based conditions to restrict which roles can be modified
- Implement SCPs to prevent self-attachment of policies
- Monitor CloudTrail for `AttachRolePolicy` API calls, especially when roles modify themselves
- Enable MFA requirements for sensitive operations
- Use IAM Access Analyzer to identify privilege escalation paths
- Restrict attachment of high-privilege AWS-managed policies like `AdministratorAccess`
- Use conditions to limit which policies can be attached (e.g., by policy name pattern)

### Detecting Abuse (CloudSIEM)

#### CloudTrail Events to Monitor

- `iam:AttachRolePolicy` -- Managed policy attached to a role; critical when the role is the same principal making the call (self-escalation)
- `sts:AssumeRole` -- Role assumption by the starting user to obtain the escalation-capable role credentials

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._
