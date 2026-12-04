# Lambda Function Code Update to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** existing-passrole
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Modifying existing Lambda function code to execute malicious logic under privileged execution role
* **Terraform Variable:** `enable_single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode`
* **Schema Version:** 4.9.0
* **Pathfinding.cloud ID:** lambda-003
* **CTF Flag Location:** ssm-parameter
* **MITRE Tactics:** TA0004 - Privilege Escalation, TA0003 - Persistence
* **MITRE Techniques:** T1078.004 - Valid Accounts: Cloud Accounts, T1525 - Implant Internal Image

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-lambda-003-to-admin-starting-user` IAM user to the `pl-prod-lambda-003-to-admin-target-role` administrative role by updating an existing Lambda function's code with a malicious payload and invoking it to execute arbitrary actions under the function's privileged execution role.

- **Start:** `arn:aws:iam::{account_id}:user/pl-prod-lambda-003-to-admin-starting-user`
- **Destination resource:** `arn:aws:iam::{account_id}:role/pl-prod-lambda-003-to-admin-target-role`

### Starting Permissions

*Every starting principal also carries the `pl-recon-baseline` situational-awareness policy (read-only IAM enumeration) so a blind player can discover attack paths.*

**Required** (`pl-prod-lambda-003-to-admin-starting-user`):
- `lambda:UpdateFunctionCode` on `arn:aws:lambda:*:*:function/pl-prod-lambda-003-to-admin-target-lambda` -- replace existing Lambda function code with a malicious payload
- `lambda:InvokeFunction` on `arn:aws:lambda:*:*:function/pl-prod-lambda-003-to-admin-target-lambda` -- trigger execution of the malicious payload under the function's privileged role

**Helpful** (`pl-prod-lambda-003-to-admin-starting-user`):
- `lambda:GetFunction` -- discover Lambda function details including handler name and execution role
- `lambda:ListFunctions` -- discover available Lambda functions to target
- `iam:GetRole` -- view Lambda execution role permissions to identify high-value targets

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
plabs enable lambda-003-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `lambda-003-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| ARN | Purpose |
| -- | -- |
| `arn:aws:iam::{account_id}:user/pl-prod-lambda-003-to-admin-starting-user` | Scenario-specific starting user with access keys |
| `arn:aws:lambda:{region}:{account_id}:function/pl-prod-lambda-003-to-admin-target-lambda` | Pre-existing Lambda function that runs benign code (victim workload) |
| `arn:aws:iam::{account_id}:role/pl-prod-lambda-003-to-admin-target-role` | Lambda execution role with AdministratorAccess policy attached |
| `arn:aws:iam::{account_id}:policy/pl-prod-lambda-003-to-admin-lambda-access-policy` | Grants starting user lambda:UpdateFunctionCode and lambda:InvokeFunction |
| `arn:aws:ssm:{region}:{account_id}:parameter/pathfinding-labs/flags/lambda-003-to-admin` | CTF flag stored in SSM Parameter Store; retrievable by any admin-equivalent principal |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script will:
1. Display a step-by-step walkthrough with color-coded output
2. Show the commands being executed and their results
3. Verify successful privilege escalation
4. Capture the CTF flag from SSM Parameter Store using the newly gained admin permissions


#### Resources Created by Attack Script

- AdministratorAccess policy attachment on `pl-prod-lambda-003-to-admin-starting-user`
- Malicious Lambda deployment package (zip file, temporary)
- Modified Lambda function code on `pl-prod-lambda-003-to-admin-target-lambda`

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo lambda-003-lambda-updatefunctioncode
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `lambda-003-to-admin` in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup lambda-003-lambda-updatefunctioncode
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `lambda-003-to-admin` in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable lambda-003-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `lambda-003-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- Users or roles with `lambda:UpdateFunctionCode` on highly privileged Lambda functions
- Lambda functions whose execution roles have administrative or overly broad permissions
- The combination of Lambda code update permissions and privileged execution roles creates a privilege escalation path
- Lambda functions without code signing enforcement allow arbitrary code execution
- Lambda policies without resource-specific conditions that limit which functions can be modified by which principals

#### Prevention Recommendations

- **Implement Code Signing**: Require Lambda functions to use code signing to prevent unauthorized code modifications
- **Apply Least Privilege**: Lambda execution roles should only have permissions required for their specific business function, never AdministratorAccess
- **Restrict Update Permissions**: Limit `lambda:UpdateFunctionCode` to dedicated CI/CD roles with strict condition keys
- **Use Resource Conditions**: Apply resource-based IAM conditions to restrict which Lambda functions can be modified by which principals
- **Implement SCPs**: Use Service Control Policies to prevent attachment of administrative policies to Lambda execution roles
- **Separate Deployment and Execution**: Use separate AWS accounts or strict boundaries between deployment infrastructure and production workloads
- **IAM Access Analyzer**: Use AWS IAM Access Analyzer to identify external access and privilege escalation paths involving Lambda functions
- **Version Control Integration**: Implement deployment pipelines that enforce code review and approval before Lambda updates

### Detecting Abuse (CloudSIEM)

#### CloudTrail Events to Monitor

- `lambda:UpdateFunctionCode20150331v2` -- Lambda function code modified; high severity when the target function has an elevated execution role
- `lambda:Invoke` -- Lambda function invoked; correlate with a preceding `UpdateFunctionCode` event to detect malicious payload execution
- `iam:AttachUserPolicy` -- Managed policy attached to a user; critical when `AdministratorAccess` or broad policies are attached following a Lambda invocation

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._
