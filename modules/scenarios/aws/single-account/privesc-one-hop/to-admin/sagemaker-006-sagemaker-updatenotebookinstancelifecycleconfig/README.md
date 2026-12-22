# SageMaker UpdateNotebookInstanceLifecycleConfig to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** existing-passrole
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $37/mo
* **Cost Estimate When Demo Executed:** $37/mo
* **Technique:** User with sagemaker:UpdateNotebookInstanceLifecycleConfig can inject malicious OnStart script into existing lifecycle config to execute code with the notebook's admin role on next restart
* **Terraform Variable:** `enable_single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** sagemaker-006
* **CTF Flag Location:** ssm-parameter
* **MITRE Tactics:** TA0004 - Privilege Escalation, TA0002 - Execution, TA0003 - Persistence
* **MITRE Techniques:** T1078.004 - Valid Accounts: Cloud Accounts, T1525 - Implant Internal Image
* **Required Preconditions:**
  - SageMaker Notebook Instance: with an admin-equivalent IAM execution role already attached and a lifecycle configuration bound at creation time
  - SageMaker Notebook Instance Lifecycle Configuration: already attached to the notebook instance (the attacker updates it in-place, not creates a new one)

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-sagemaker-006-to-admin-starting-user` IAM user to the `pl-prod-sagemaker-006-to-admin-notebook-role` administrative role by injecting a malicious OnStart script into the existing lifecycle configuration attached to the `pl-prod-sagemaker-006-to-admin-notebook` SageMaker notebook instance, causing it to execute arbitrary code with admin credentials when the notebook is next restarted.

- **Start:** `arn:aws:iam::{account_id}:user/pl-prod-sagemaker-006-to-admin-starting-user`
- **Destination resource:** `arn:aws:iam::{account_id}:role/pl-prod-sagemaker-006-to-admin-notebook-role`

### Starting Permissions

*Every starting principal also carries the `pl-recon-baseline` situational-awareness policy (read-only IAM enumeration) so a blind player can discover attack paths.*

**Required** (`pl-prod-sagemaker-006-to-admin-starting-user`):
- `sagemaker:UpdateNotebookInstanceLifecycleConfig` on `*` -- modify the existing lifecycle configuration's OnStart script to inject malicious code

**Helpful** (`pl-prod-sagemaker-006-to-admin-starting-user`):
- `sagemaker:StopNotebookInstance` -- self-trigger the restart cycle in the demo; not needed if waiting for a natural restart by an admin or automated process
- `sagemaker:StartNotebookInstance` -- self-trigger the restart cycle in the demo; not needed if waiting for a natural restart by an admin or automated process
- `sagemaker:DescribeNotebookInstance` -- view notebook details, status, and attached execution role to discover the target
- `sagemaker:DescribeNotebookInstanceLifecycleConfig` -- view the current lifecycle config contents before modifying it
- `sagemaker:ListNotebookInstances` -- discover available notebook instances to target
- `iam:GetRole` -- verify the notebook's execution role has admin permissions

## Self-hosted Lab Setup

### Prerequisites

1. Install the `plabs` CLI:
   ```bash
   brew install pathfinding-labs/tap/plabs
   ```
2. Configure your AWS profiles in `~/.plabs/plabs.yaml` (or run `plabs init` if you haven't already)

### Deploy with plabs non-interactive

```bash
plabs enable sagemaker-006-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `sagemaker-006-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| ARN | Purpose |
| -- | -- |
| `arn:aws:iam::{account_id}:user/pl-prod-sagemaker-006-to-admin-starting-user` | Scenario-specific starting user with access keys and sagemaker:UpdateNotebookInstanceLifecycleConfig permission |
| `arn:aws:sagemaker:{region}:{account_id}:notebook-instance/pl-prod-sagemaker-006-to-admin-notebook` | SageMaker notebook instance running ml.t3.medium with admin execution role and pre-attached lifecycle configuration |
| `arn:aws:sagemaker:{region}:{account_id}:notebook-instance-lifecycle-config/pl-prod-sagemaker-006-to-admin-lifecycle-config` | Lifecycle configuration pre-attached to the notebook instance; the attacker modifies its OnStart script in-place |
| `arn:aws:iam::{account_id}:role/pl-prod-sagemaker-006-to-admin-notebook-role` | Notebook execution role with AdministratorAccess policy attached |
| `arn:aws:ssm:{region}:{account_id}:parameter/pathfinding-labs/flags/sagemaker-006-to-admin` | CTF flag stored in SSM Parameter Store; retrievable by any admin-equivalent principal |
| `arn:aws:s3:::pl-prod-sagemaker-006-to-admin-proof-{account_id}-{resource_suffix}` | Proof bucket; the malicious OnStart script (running as the notebook's admin role) writes the SSM flag value here for the attacker to retrieve |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script will:
1. Display a step-by-step walkthrough with color-coded output
2. Show the commands being executed and their results
3. Describe the existing lifecycle configuration attached to the notebook
4. Update the existing lifecycle configuration's OnStart script with a malicious payload that reads the CTF flag from SSM Parameter Store and writes the value to the proof bucket, using the notebook's admin execution role
5. Stop the notebook instance and wait for it to reach Stopped state
6. Start the notebook and wait for the lifecycle script to execute with the notebook's admin role
7. Verify the flag proof object appears in the S3 proof bucket, confirming code execution as the admin role
8. Capture the CTF flag by reading its value back out of the proof object

**Note**: The demo includes wait times for the notebook to stop (~2-3 minutes) and start (~5-8 minutes), as SageMaker notebook state transitions take several minutes to complete.

#### Resources Created by Attack Script

- Modified OnStart script content in the existing lifecycle configuration (the benign placeholder script is replaced with a payload that reads the SSM flag and writes it to the proof bucket)
- A proof object written to the S3 proof bucket by the notebook's admin execution role (`s3://pl-prod-sagemaker-006-to-admin-proof-{account_id}-{resource_suffix}/results/flag-proof.txt`)

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable sagemaker-006-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `sagemaker-006-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **High-Risk Execution Roles**: SageMaker notebook instances configured with highly privileged execution roles (especially AdministratorAccess or similar broad permissions)
- **Broad Lifecycle Config Update Permissions**: IAM principals with `sagemaker:UpdateNotebookInstanceLifecycleConfig` on wildcard resources, particularly when notebooks in the account have admin-equivalent execution roles
- **Privilege Escalation Path via Lifecycle Config Modification**: Direct privilege escalation path from lifecycle config update permissions to administrative access through notebook execution roles -- unlike sagemaker-005, no CreateLifecycleConfig or UpdateNotebookInstance permissions are needed
- **Overprivileged ML Infrastructure**: Machine learning infrastructure components running with permissions exceeding their operational requirements
- **Lifecycle Configuration Integrity Risk**: Existing lifecycle configurations that can be modified in-place by non-administrative users, creating a persistent backdoor vector

#### Prevention Recommendations

- **Principle of Least Privilege for Execution Roles**: Never grant SageMaker notebook execution roles administrative access. Scope execution roles to only the specific S3 buckets, data sources, and AWS services required for data science workloads
- **Restrict Lifecycle Config Update Permissions**: Limit `sagemaker:UpdateNotebookInstanceLifecycleConfig` to infrastructure administrators only. This single permission is sufficient for privilege escalation when a notebook already has a lifecycle config attached
- **Implement Resource-Based Conditions**: Use IAM condition keys to restrict which lifecycle configurations can be updated: `"Condition": {"StringLike": {"sagemaker:LifecycleConfigName": ["approved-config-*"]}}`
- **Monitor Lifecycle Config Content Changes**: Alert on any `UpdateNotebookInstanceLifecycleConfig` API call, as the script content changes are the core of this attack -- no other API calls are required
- **Use SCPs for Guardrails**: Implement Service Control Policies to prevent creation of SageMaker execution roles with administrative permissions
- **Audit Existing Notebooks**: Regularly audit all SageMaker notebook instances for overprivileged execution roles and pre-attached lifecycle configurations that could be modified

### Detecting Abuse (CloudSIEM)

#### CloudTrail Events to Monitor

- `sagemaker:UpdateNotebookInstanceLifecycleConfig` -- existing lifecycle configuration's OnStart or OnCreate script modified in-place; this is the only required API call for the attack and is high severity when any notebook using this config has a privileged execution role
- `sagemaker:StopNotebookInstance` -- notebook instance stopped; when followed by a lifecycle config update and start, indicates potential injection setup
- `sagemaker:StartNotebookInstance` -- notebook instance started; the modified lifecycle script executes here with the notebook's execution role credentials
- `ssm:GetParameter` -- parameter retrieved by the notebook's execution role identity (not the attacker's identity); watch for this call originating from a SageMaker notebook execution role shortly after an `UpdateNotebookInstanceLifecycleConfig` + restart sequence
- `s3:PutObject` -- object written by the notebook's execution role identity to a bucket it has no ordinary business writing to; this is how the script exfiltrates data it accessed to the attacker

Monitor for `UpdateNotebookInstanceLifecycleConfig` followed by `StopNotebookInstance` + `StartNotebookInstance` as this minimal sequence indicates potential exploitation. Unlike sagemaker-005, no `CreateNotebookInstanceLifecycleConfig` or `UpdateNotebookInstance` calls appear in this attack pattern.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._
