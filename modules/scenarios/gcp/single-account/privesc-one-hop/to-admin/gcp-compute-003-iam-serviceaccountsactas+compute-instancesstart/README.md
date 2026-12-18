# Compute Engine Stopped VM Metadata Inject + Start with actAs to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** existing-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $1/mo
* **Cost Estimate When Demo Executed:** $7/mo
* **Technique:** Inject a root startup script into an existing STOPPED Compute Engine VM via `compute.instances.setMetadata` (where `iam.serviceAccounts.actAs` on the attached service account is enforced asynchronously), then `compute.instances.start` the VM so the script runs on boot, reads the attached service account's OAuth token from the GCE metadata endpoint, and calls `projects.setIamPolicy` as that service account to grant the starting service account `roles/owner`
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-compute-003
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation
* **MITRE Techniques:** T1098.001 - Account Manipulation: Additional Cloud Credentials, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cmp003-start` service account to the `roles/owner` permissions of the `pl-prod-cmp003-target` service account by injecting a root startup script into the existing stopped `pl-cmp003-target-vm` instance, starting it, and letting the script call `projects.setIamPolicy` as the attached target service account to grant the starting service account `roles/owner`.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp003-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp003-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-cmp003-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp003-target@{project_id}.iam.gserviceaccount.com` -- GCP enforces actAs asynchronously at `setMetadata` time on the service account attached to the target VM (the GCP analog of AWS `iam:PassRole`; `actas_required`)
- `compute.instances.setMetadata` on `//compute.googleapis.com/projects/{project_id}` -- inject the escalation startup script into the existing stopped VM's metadata, the core of the technique
- `compute.instances.start` on `//compute.googleapis.com/projects/{project_id}` -- start the stopped VM so the injected startup script executes on boot (requires the instance to be in `TERMINATED`/`SUSPENDED` state)

**Helpful** (`pl-prod-cmp003-start`):
- `compute.instances.get` -- read the current metadata fingerprint required by `setMetadata` and verify the instance is `TERMINATED`; substitutable recon, not required at the API level if the fingerprint is already known
- `compute.instances.list` -- enumerate stopped VM instances to find targets with privileged service accounts attached
- `resourcemanager.projects.getIamPolicy` -- read the project's current IAM policy so the on-VM `setIamPolicy` preserves existing bindings
- `resourcemanager.projects.get` -- required by `gcloud compute instances add-metadata`/`start` only: gcloud calls `GET /v1/projects/{id}` unconditionally; not needed with the raw compute API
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
plabs enable gcp-compute-003-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-compute-003-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp003-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp003-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project; attached to the pre-created stopped VM |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cmp003-target` | The privilege the injected startup script exercises when it calls `setIamPolicy` as the target; also natively includes `secretmanager.versions.access` |
| `//compute.googleapis.com/projects/{project_id}/zones/{region}-a/instances/pl-cmp003-target-vm` | Pre-created `e2-micro` VM, left in `TERMINATED` state with `pl-prod-cmp003-target` attached -- the instance the attacker injects a startup script into and starts |
| Custom role `gcp_compute_003_sa_actas_min` bound to `pl-prod-cmp003-start` on `pl-prod-cmp003-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone, enforced asynchronously at `setMetadata` time. Not visible in `gcloud projects get-iam-policy` |
| Custom role `gcp_compute_003_req` bound to `pl-prod-cmp003-start` at the project level | The compute half of the vulnerability: `compute.instances.setMetadata` and `compute.instances.start` |
| Custom role `gcp_compute_003_help` bound to `pl-prod-cmp003-start` at the project level | The helpful permissions: `compute.instances.{get,list}`, `resourcemanager.projects.{get,getIamPolicy}`, `iam.serviceAccounts.{list,getIamPolicy}` |
| IAM binding: `roles/iam.serviceAccountTokenCreator` on `pl-prod-cmp003-start` granted to the deployer identity | Lets the demo impersonate the starting service account without static keys |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-compute-003-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode (`gcloud compute instances add-metadata` + `start`) and `--api-only` (the raw compute `instances.setMetadata` + `instances.start` v1 REST API via `curl`, polling the returned zone operations). Both impersonate the starting service account through the `serviceAccountTokenCreator` grant Terraform gave your ADC identity.

The script will:
1. Retrieve all configuration from Terraform outputs -- no manual credential setup required
2. Confirm the starting service account's identity (via tokeninfo) and that it cannot yet read the CTF flag (no project role)
3. Build the on-VM startup script that reads the attached service account's OAuth token from the GCE metadata endpoint, reads the current project IAM policy, appends the starting service account to `roles/owner` (preserving existing bindings), and writes it back via `setIamPolicy`
4. Inject the startup script into the stopped VM's metadata with `compute.instances.setMetadata` as the starting service account (actAs on the target service account is enforced asynchronously at this step)
5. Start the stopped VM with `compute.instances.start` so the injected script runs on boot (the call requires the instance to be `TERMINATED`/`SUSPENDED`)
6. Poll the project IAM policy until the starting service account appears in `roles/owner`
7. Read the CTF flag from Secret Manager using the starting service account's own (newly elevated) credentials -- no stolen token is involved

A note on why the attack is self-contained: the target service account's OAuth token is read from the GCE metadata endpoint, which is reachable only from inside the VM. The IAM mutation happens on the VM itself, so the token never leaves the instance and no attacker-controlled callback endpoint is required. The win is the `setIamPolicy` call the script performs as the target, not credential exfiltration.

#### Resources Created by Attack Script

- A root startup script written into the metadata of the pre-created VM `pl-cmp003-target-vm` (key `startup-script`)
- The VM `pl-cmp003-target-vm` transitioned from `TERMINATED` to `RUNNING`
- A `roles/owner` project IAM binding for `pl-prod-cmp003-start` (the IAM mutation performed on-VM by the startup script)
- A startup-script log at `/var/log/pl-cmp003-setiam.log` on the VM
- A temporary local file holding the startup script (removed automatically at exit)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-compute-003-iam-serviceaccountsactas+compute-instancesstart
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-compute-003-iam-serviceaccountsactas+compute-instancesstart
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-compute-003-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-compute-003-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **`iam.serviceAccounts.actAs` on a service account that holds privileged project roles**: `pl-prod-cmp003-start` holds actAs on `pl-prod-cmp003-target`, which holds `roles/owner`. The binding is SA-scoped, so it does not appear in `gcloud projects get-iam-policy`; detection requires inspecting each service account's own IAM policy.
- **`compute.instances.setMetadata` + `compute.instances.start` + `iam.serviceAccounts.actAs` delivered through custom roles**: The trio hides inside small custom roles rather than `roles/compute.instanceAdmin.v1` or `roles/iam.serviceAccountUser`. Tools that only model predefined roles will report this project as clean.
- **A stopped VM with a privileged service account attached that a lower-privileged principal can start**: A `TERMINATED` instance running as a `roles/owner` service account is a dormant escalation primitive -- whoever can set its metadata and start it inherits that identity on boot.
- **Graph-aware privilege escalation path**: `pl-prod-cmp003-start` -> (actAs + `compute.instances.setMetadata` + `compute.instances.start`) -> `roles/owner`, connecting the actAs grant, the compute permissions, and the target VM's attached service account bindings.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` on a privileged service account with `compute.instances.setMetadata`/`start`**: Treat the pairing as a single toxic combination, like AWS `iam:PassRole` plus a run-with-role permission.
- **Apply least privilege to service accounts attached to VMs**: A VM identity that only needs to call one API should not hold `roles/owner` or `resourcemanager.projects.setIamPolicy`.
- **Restrict who can modify instance metadata and start/stop instances**: `compute.instances.setMetadata` on a VM with a privileged attached service account is equivalent to code execution as that identity; scope these permissions tightly and prefer OS Login or managed startup over mutable metadata.
- **Restrict actAs grants**: Prefer SA-scoped bindings with IAM Conditions over project-wide `roles/iam.serviceAccountUser`, and remove unused grants surfaced by IAM Recommender.
- **Delete or de-privilege dormant stopped VMs**: A long-lived `TERMINATED` instance running as a privileged service account is a standing liability; remove it or swap its attached identity for a least-privilege one.
- **Model custom roles in CSPM and graph tooling**: This scenario's whole attack surface lives in custom roles; detection keyed on predefined role membership misses it.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `compute.googleapis.com/v1.compute.instances.setMetadata` -- instance metadata was modified; critical when the `startup-script` key is set on a VM whose attached service account holds elevated roles, and when the caller does not otherwise hold that service account's permissions (inspect the attached SA rather than looking for a standalone actAs event)
- `compute.googleapis.com/v1.compute.instances.start` -- a stopped instance was started; a corroborating signal when it immediately follows a `setMetadata` call that injected a startup script
- `cloudresourcemanager.googleapis.com/SetIamPolicy` -- the project IAM policy was changed; critical when it adds a new `roles/owner` member, or when the call originates from a VM-attached service account shortly after that VM was started
- `secretmanager.googleapis.com/AccessSecretVersion` -- a secret version was read; investigate when the caller is a service account that was granted `roles/owner` moments earlier

**Inject-Start-Mutate Chain Pattern**:
- A `setMetadata` call setting `startup-script` on a stopped VM with a privileged attached service account, followed by `start`, then a `SetIamPolicy` adding the calling principal to `roles/owner`, then data access by that principal, is a strong signal of actAs-based privilege escalation via Compute Engine. Because the attached SA's token never leaves the VM, there is no exfiltration step to catch; the IAM policy change is the detection point.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-compute-003](https://pathfinding.cloud/paths/gcp/gcp-compute-003) -- catalog entry for this privilege escalation path
- [Compute Engine: Set and remove custom metadata (`startup-script`)](https://cloud.google.com/compute/docs/metadata/setting-custom-metadata) -- how instance metadata and startup scripts work
- [Compute Engine: Service accounts and the metadata server](https://cloud.google.com/compute/docs/access/create-enable-service-accounts-for-instances) -- how a VM reads its attached service account's token from the metadata endpoint
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) -- the permission GCP checks when a principal attaches or uses a service account's identity
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) -- Account Manipulation: Additional Cloud Credentials
