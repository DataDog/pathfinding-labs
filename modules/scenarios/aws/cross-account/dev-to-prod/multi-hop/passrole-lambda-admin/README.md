# Dev to Prod via Lambda PassRole to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** privilege-chaining
* **Path Type:** cross-account
* **Target:** to-admin
* **Points:** 30
* **Environments:** dev, prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Multi-hop cross-account privilege escalation using PassRole to create Lambda with admin role
* **Terraform Variable:** `enable_cross_account_dev_to_prod_multi_hop_passrole_lambda_admin`
* **Schema Version:** 4.9.0
* **CTF Flag Location:** ssm-parameter
* **MITRE Tactics:** TA0004 - Privilege Escalation, TA0008 - Lateral Movement
* **MITRE Techniques:** T1078.004 - Valid Accounts: Cloud Accounts, T1648 - Serverless Execution, T1098 - Account Manipulation

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-dev-passrole-lambda-admin-starting-user` IAM user in the dev account to the `pl-Lambda-admin` administrative role in the prod account by chaining three role assumptions — including a cross-account hop — and then abusing `iam:PassRole` to create a Lambda function that executes with full admin privileges.

- **Start:** `arn:aws:iam::{dev_account_id}:user/pl-dev-passrole-lambda-admin-starting-user`
- **Destination resource:** `arn:aws:iam::{prod_account_id}:role/pl-Lambda-admin`

### Starting Permissions

**Required** (`pl-dev-passrole-lambda-admin-starting-user`):
- `iam:PassRole` on `arn:aws:iam::{prod_account_id}:role/pl-Lambda-admin` -- allows passing the admin role to the Lambda service when creating a function
- `lambda:CreateFunction` on `*` -- allows creating the Lambda function with the passed admin role
- `lambda:InvokeFunction` on `*` -- allows invoking the Lambda function to execute as the admin role

**Helpful** (`pl-dev-passrole-lambda-admin-starting-user`):
- `iam:ListRoles` -- discover roles that can be passed to Lambda
- `lambda:ListFunctions` -- view existing Lambda functions
- `iam:GetRole` -- view role permissions and trust policies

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
plabs enable passrole-lambda-admin-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `passrole-lambda-admin-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| ARN | Purpose |
|-----|---------|
| `arn:aws:iam::{dev_account_id}:role/pl-lambda-prod-updater` | Dev role assumed by starting user; bridges dev to prod |
| `arn:aws:iam::{prod_account_id}:role/pl-lambda-updater` | Prod role trusted by dev role; holds PassRole + Lambda permissions |
| `arn:aws:iam::{prod_account_id}:role/pl-Lambda-admin` | Admin role passable to Lambda; grants full administrative access |
| `arn:aws:ssm:{region}:{prod_account_id}:parameter/pathfinding-labs/flags/passrole-lambda-admin-to-admin` | CTF flag stored in SSM Parameter Store; readable with admin permissions |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script will:

1. **Verification**: Check current identity and permissions of the starting dev user
2. **First Role Assumption**: Assume the dev lambda-prod-updater role
3. **Cross-Account Role Assumption**: Assume the prod lambda-updater role cross-account
4. **PassRole Abuse**: Create a Lambda function using the admin role
5. **Admin Verification**: Invoke the Lambda function to confirm admin access
6. **Flag Capture**: Retrieve the CTF flag from SSM Parameter Store using Lambda's admin execution role
7. **Cleanup**: Remove the created Lambda function

#### Resources Created by Attack Script

- A temporary Lambda function in the prod account using the `pl-Lambda-admin` role

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo passrole-lambda-admin
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `passrole-lambda-admin-to-admin` in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup passrole-lambda-admin
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `passrole-lambda-admin-to-admin` in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable passrole-lambda-admin-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `passrole-lambda-admin-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- IAM role `pl-lambda-updater` in the prod account holds `iam:PassRole` on a role with `AdministratorAccess`, creating a privilege escalation path from the dev account
- Cross-account trust relationship allows a dev account role (`pl-lambda-prod-updater`) to assume a prod account role (`pl-lambda-updater`) that holds sensitive PassRole permissions
- The `pl-Lambda-admin` role has a trust policy permitting the Lambda service to assume it with full administrative privileges, and that role is passable by a non-admin principal
- Multi-hop role assumption chain (dev user → dev role → prod role → Lambda admin) is detectable as a privilege escalation path via graph-based IAM analysis

#### Prevention Recommendations

1. **Principle of Least Privilege**: Avoid granting `iam:PassRole` permissions unless absolutely necessary; scope PassRole with `iam:PassedToService` and `iam:ResourceTag` conditions
2. **Cross-Account Restrictions**: Limit cross-account role assumptions to specific use cases; require `aws:PrincipalOrgID` or explicit account conditions in trust policies
3. **Multi-Hop Prevention**: Avoid creating long chains of role assumptions; use direct access where possible and enforce SCP controls on cross-account assumptions
4. **Role Trust Policies**: Use more restrictive trust policies for service roles; require `iam:AssociatedResourceArn` conditions where supported
5. **PassRole Monitoring**: Monitor and alert on `iam:PassRole` usage, especially when the passed role has elevated permissions
6. **Regular Audits**: Regularly audit cross-account permissions and PassRole usage using IAM Access Analyzer cross-account findings
7. **Service Role Restrictions**: Limit which roles can be passed to which services using `iam:PassedToService` conditions in PassRole policies

### Detecting Abuse (CloudSIEM)

#### CloudTrail Events to Monitor

- `sts:AssumeRole` -- role assumption from the dev starting user into `pl-lambda-prod-updater`; alert when a cross-account assumption chain originates from a dev account principal
- `sts:AssumeRole` -- cross-account role assumption from `pl-lambda-prod-updater` (dev) into `pl-lambda-updater` (prod); high severity when the source account is a non-prod account
- `lambda:CreateFunction20150331` -- new Lambda function created; inspect the `role` field in request parameters to identify the role being passed — a privileged role ARN here is the CloudTrail signal for PassRole; high severity when the role resolves to a privileged role
- `lambda:Invoke` -- invocation of the newly created Lambda function; correlate with the preceding `CreateFunction` to detect execution-after-creation patterns

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._
