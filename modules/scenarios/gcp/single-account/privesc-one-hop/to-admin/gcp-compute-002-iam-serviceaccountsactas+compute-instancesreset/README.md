# Compute Engine Running VM Metadata Inject + Reset with actAs to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** existing-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $8/mo
* **Cost Estimate When Demo Executed:** $8/mo
* **Technique:** Inject a root startup script into an existing running Compute Engine VM's metadata via `compute.instances.setMetadata` (authorized by `iam.serviceAccounts.actAs` on the attached service account) and hard-reboot it with `compute.instances.reset`; on boot the script reads the attached SA's token from the GCE metadata endpoint and calls `projects.setIamPolicy` as that SA to grant the starting service account `roles/owner`
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-compute-002
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation
* **MITRE Techniques:** T1098.001 - Account Manipulation: Additional Cloud Credentials, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cmp002-start` service account to the `roles/owner` permissions of the `pl-prod-cmp002-target` service account by injecting a root startup script into the existing running VM `pl-cmp002-target-vm`, hard-resetting it, and having the on-VM script call `projects.setIamPolicy` as the attached service account to grant the starting service account `roles/owner`.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp002-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp002-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-cmp002-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp002-target@{project_id}.iam.gserviceaccount.com` -- GCP enforces actAs asynchronously at `setMetadata` time on the service account attached to the target VM (the GCP analog of AWS `iam:PassRole`; `actas_required`)
- `compute.instances.setMetadata` on `//compute.googleapis.com/projects/{project_id}` -- inject the escalation startup script into the existing VM's metadata, the core of the technique
- `compute.instances.reset` on `//compute.googleapis.com/projects/{project_id}` -- hard-reboot the running VM so the injected startup script executes on next boot

**Helpful** (`pl-prod-cmp002-start`):
- `compute.instances.get` -- read the current metadata fingerprint that `setMetadata` requires; substitutable recon, not required at the API level if the fingerprint is already known from prior enumeration
- `compute.instances.list` -- enumerate running VM instances to find targets with privileged service accounts attached
- `resourcemanager.projects.getIamPolicy` -- read the project's current IAM policy so the on-VM `setIamPolicy` call preserves existing bindings
- `resourcemanager.projects.get` -- required by `gcloud compute instances add-metadata`/`reset` only: gcloud calls `GET /v1/projects/{id}` unconditionally; not needed with the raw compute API
- `iam.serviceAccounts.list` -- enumerate service accounts in the project to identify privileged actAs targets
- `iam.serviceAccounts.getIamPolicy` -- inspect service account IAM policies to find accounts on which the attacker holds `iam.serviceAccounts.actAs`

## Self-hosted Lab Setup

### Prerequisites

1. Install the `plabs` CLI:
   ```bash
   brew install pathfinding-labs/tap/plabs
   ```
2. Configure your GCP project and credentials in `~/.plabs/plabs.yaml` (or run `plabs init` if you haven't already)
3. Make sure your `gcloud` CLI login and Application Default Credentials are the SAME identity: `gcloud auth login --update-adc` (Terraform reads ADC to determine your identity and grants it impersonation rights; demo scripts use the `gcloud` CLI session, so a mismatch causes `--impersonate-service-account` calls to fail)

### Deploy with plabs non-interactive

```bash
plabs enable gcp-compute-002-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-compute-002-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp002-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own beyond the minimal custom roles below |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp002-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project; attached to the existing running VM |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cmp002-target` | The privilege the injected startup script exercises when it calls `setIamPolicy` as the target |
| `//compute.googleapis.com/projects/{project_id}/zones/{region}-a/instances/pl-cmp002-target-vm` | Pre-created, running `e2-micro` Debian 12 VM with `pl-prod-cmp002-target` attached (`cloud-platform` scope) and an ephemeral external IP; the existing resource the attacker injects metadata into and hard-reboots |
| Custom role `gcp_compute_002_sa_actas_min` bound to `pl-prod-cmp002-start` on `pl-prod-cmp002-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone, enforced async at `setMetadata` time. Not visible in `gcloud projects get-iam-policy` |
| Custom role `gcp_compute_002_req` bound to `pl-prod-cmp002-start` at the project level | The compute half of the vulnerability: `compute.instances.setMetadata` and `compute.instances.reset` |
| Custom role `gcp_compute_002_help` bound to `pl-prod-cmp002-start` at the project level | The helpful permissions: `compute.instances.{get,list}`, `resourcemanager.projects.{get,getIamPolicy}`, `iam.serviceAccounts.{list,getIamPolicy}` |
| IAM binding: `roles/iam.serviceAccountTokenCreator` on `pl-prod-cmp002-start` granted to the deployer identity | Lets the demo impersonate the starting service account without static keys |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-compute-002-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode (`gcloud compute instances add-metadata` + `reset`) and `--api-only` (the raw compute v1 `setMetadata` + `reset` REST API via `curl`, polling the zone operation because actAs is enforced asynchronously). Both impersonate the starting service account through the `serviceAccountTokenCreator` grant Terraform gave your ADC identity.

The script will:
1. Retrieve all configuration from Terraform outputs -- no manual credential setup required
2. Confirm the starting service account's identity (via tokeninfo) and that it cannot read the CTF flag (no project role)
3. Build a root startup script that, on the VM, reads the attached service account's OAuth2 token from the GCE metadata endpoint, reads the current project IAM policy, appends the starting service account to `roles/owner` (preserving existing bindings), and writes it back via `setIamPolicy`
4. Read the existing VM's current metadata fingerprint (required by `setMetadata`), then inject the startup script into `pl-cmp002-target-vm`'s metadata as the starting service account (actAs is enforced here, asynchronously)
5. Hard-reset the VM with `compute.instances.reset` so the injected script runs on next boot
6. Poll the project IAM policy until the starting service account appears in `roles/owner`
7. Read the CTF flag from Secret Manager using the starting service account's own (newly elevated) credentials -- no stolen token is involved

A note on why the demo mutates IAM on the VM instead of exfiltrating a token: the attached service account's token is only reachable from the GCE metadata endpoint inside the VM, never exposed to the attacker. By performing the `setIamPolicy` call from within the booted VM, the attack needs no attacker-controlled callback endpoint -- the token never leaves the instance, and the value of the reboot is the IAM mutation the on-VM script performs.

#### Resources Created by Attack Script

- A `startup-script` metadata entry injected into the existing VM `pl-cmp002-target-vm` (merged with existing metadata, preserving the current fingerprint)
- A hard reset of the running VM (`compute.instances.reset`)
- A `roles/owner` project IAM binding for `pl-prod-cmp002-start` (the IAM mutation performed on the VM)
- A startup-script log on the VM at `/var/log/pl-cmp002-setiam.log`
- A temporary file holding the startup script (removed automatically at exit)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-compute-002-iam-serviceaccountsactas+compute-instancesreset
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-compute-002-iam-serviceaccountsactas+compute-instancesreset
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-compute-002-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-compute-002-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **`iam.serviceAccounts.actAs` on a service account that is attached to a VM and holds privileged project roles**: `pl-prod-cmp002-start` holds actAs on `pl-prod-cmp002-target`, which is attached to the running VM and holds `roles/owner`. The binding is SA-scoped, so it does not appear in `gcloud projects get-iam-policy`; detection requires inspecting each service account's own IAM policy.
- **`compute.instances.setMetadata` + `compute.instances.reset` + `iam.serviceAccounts.actAs` delivered through custom roles**: The trio hides inside small custom roles rather than `roles/compute.instanceAdmin.v1` or `roles/iam.serviceAccountUser`. Tools that only model predefined roles will report this project as clean.
- **A running VM whose attached service account is more privileged than the principals who can edit its metadata**: Anyone with `setMetadata` + `reset` on `pl-cmp002-target-vm` can run arbitrary code as `roles/owner`, because the VM's attached SA holds `roles/owner`.
- **Graph-aware privilege escalation path**: `pl-prod-cmp002-start` -> (actAs + `compute.instances.setMetadata` + `compute.instances.reset`) -> VM running as `roles/owner`, connecting the actAs grant, the compute permissions and the attached SA's project bindings.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` on a privileged service account with `compute.instances.setMetadata`/`reset`**: Treat the pairing as a single toxic combination, like AWS `iam:PassRole` plus `ec2:ModifyInstanceAttribute`/compute metadata write.
- **Apply least privilege to service accounts attached to VMs**: A workload that only needs to call a few APIs should not run as `roles/owner`; scope the attached SA tightly so metadata injection yields little.
- **Restrict actAs grants**: Prefer SA-scoped bindings with IAM Conditions over project-wide `roles/iam.serviceAccountUser`, and remove unused grants surfaced by IAM Recommender.
- **Lock down instance metadata editing**: Limit `compute.instances.setMetadata` and `compute.instances.reset` to a small set of operators, and consider blocking project/instance startup-script metadata via organization policy where possible.
- **Model custom roles in CSPM and graph tooling**: This scenario's whole attack surface lives in custom roles; detection keyed on predefined role membership misses it.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `compute.googleapis.com/v1.compute.instances.setMetadata` -- instance metadata was modified; critical when a `startup-script` key is added to a running VM whose attached service account holds privileged roles, especially when the calling principal is not the usual owner of that instance
- `compute.googleapis.com/v1.compute.instances.reset` -- a VM was hard-reset; a corroborating signal when it immediately follows a `setMetadata` that injected a `startup-script`
- `cloudresourcemanager.googleapis.com/SetIamPolicy` -- the project IAM policy was changed; critical when it adds a new `roles/owner` member, or when the call originates from a VM's attached service account shortly after that VM was reset
- `secretmanager.googleapis.com/AccessSecretVersion` -- a secret version was read; investigate when the caller is a service account that was granted `roles/owner` moments earlier

**Inject-Reset-Mutate Chain Pattern**:
- A `setMetadata` adding a `startup-script` to a privileged VM, immediately followed by a `reset`, then a `SetIamPolicy` (from the VM's attached SA) adding the metadata-writer to `roles/owner`, then data access by that principal, is a strong signal of metadata-injection privilege escalation. Because the attached SA's token never leaves the VM, there is no exfiltration step to catch; the metadata write, the reset, and the IAM policy change are the detection points.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-compute-002](https://pathfinding.cloud/paths/gcp/gcp-compute-002) -- catalog entry for this privilege escalation path
- [Compute Engine: Set and query instance metadata](https://cloud.google.com/compute/docs/metadata/setting-custom-metadata) -- how `setMetadata` and startup scripts work
- [Compute Engine: Reset an instance](https://cloud.google.com/compute/docs/instances/reset-instance) -- hard-reboot behavior
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) -- the permission enforced when binding a service account to a VM
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) -- Account Manipulation: Additional Cloud Credentials
