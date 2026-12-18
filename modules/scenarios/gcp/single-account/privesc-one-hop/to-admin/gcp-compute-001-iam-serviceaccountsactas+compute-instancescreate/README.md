# Compute Engine VM Create with actAs to Admin (SA Token via Metadata)

* **Category:** Privilege Escalation
* **Sub-Category:** new-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Create a Compute Engine VM via `iam.serviceAccounts.actAs` + `compute.instances.create` with a privileged target service account attached and a root startup script that reads the attached SA's OAuth token from the GCE metadata endpoint and calls `cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy` as that SA to grant the starting service account `roles/owner` (an on-VM IAM mutation, not token exfiltration)
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-compute-001
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation
* **MITRE Techniques:** T1098.001 - Account Manipulation: Additional Cloud Credentials, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cmp001-start` service account to the `roles/owner` permissions of the `pl-prod-cmp001-target` service account by creating a Compute Engine VM with the target service account attached and a root startup script that reads the target's OAuth token from the GCE metadata endpoint and calls `projects.setIamPolicy` to grant the starting service account `roles/owner`.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp001-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp001-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-cmp001-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp001-target@{project_id}.iam.gserviceaccount.com` -- GCP enforces `actAs` asynchronously at VM creation when a service account is attached via the `instances.insert` `serviceAccounts` field (the GCP analog of `iam:PassRole`; `actas_required`). The insert returns `RUNNING` but the zone operation fails if `actAs` is absent.
- `compute.instances.create` on `//compute.googleapis.com/projects/{project_id}` -- create the new Compute Engine VM instance, the core of the technique
- `compute.instances.setServiceAccount` on `//compute.googleapis.com/projects/{project_id}` -- enforced synchronously by `instances.insert` when the create body includes a `serviceAccounts` field (403 if absent)
- `compute.instances.setMetadata` on `//compute.googleapis.com/projects/{project_id}` -- enforced synchronously by `instances.insert` when the create body includes a `metadata` field (the startup script lives here)
- `compute.disks.create` on `//compute.googleapis.com/projects/{project_id}` -- create the boot disk for the new VM
- `compute.subnetworks.use` on `//compute.googleapis.com/projects/{project_id}` -- attach the VM to a VPC subnetwork
- `compute.subnetworks.useExternalIp` on `//compute.googleapis.com/projects/{project_id}` -- assign an external IP so the VM can reach the Cloud Resource Manager API for the `setIamPolicy` call

**Helpful** (`pl-prod-cmp001-start`):
- `compute.instances.get` -- required by `gcloud compute instances create` only: gcloud GETs the instance after creation to display it; not needed with the raw `compute.instances.insert` API
- `resourcemanager.projects.get` -- required by `gcloud compute instances create` only: gcloud calls `GET /v1/projects/{id}` unconditionally; not needed with the raw `compute.instances.insert` API
- `compute.instances.list` -- enumerate existing VM instances in the project for context
- `compute.zones.list` -- discover available zones when targeting a specific region
- `resourcemanager.projects.getIamPolicy` -- read the project's current IAM policy so the on-VM `setIamPolicy` preserves existing bindings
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
plabs enable gcp-compute-001-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-compute-001-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp001-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own beyond the two custom roles below |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cmp001-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cmp001-target` | The privilege the on-VM startup script exercises when it calls `setIamPolicy` as the target. `roles/owner` natively includes `secretmanager.versions.access`, so no separate secretAccessor grant is needed |
| Custom role `gcp_compute_001_sa_actas_min` bound to `pl-prod-cmp001-start` on `pl-prod-cmp001-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone, which Compute Engine checks when a VM attaches it. Not visible in `gcloud projects get-iam-policy` |
| Custom role `gcp_compute_001_req` bound to `pl-prod-cmp001-start` at the project level | The compute half of the vulnerability: `compute.instances.{create,setServiceAccount,setMetadata}`, `compute.disks.create`, `compute.subnetworks.{use,useExternalIp}` |
| Custom role `gcp_compute_001_help` bound to `pl-prod-cmp001-start` at the project level | The helpful permissions: `compute.instances.{get,list}`, `compute.zones.list`, `resourcemanager.projects.{get,getIamPolicy}`, `iam.serviceAccounts.{list,getIamPolicy}` |
| IAM binding: `roles/iam.serviceAccountTokenCreator` on `pl-prod-cmp001-start` granted to the deployer identity | Lets the demo impersonate the starting service account without static keys |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-compute-001-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode (`gcloud compute instances create`) and `--api-only` (the raw `compute.instances.insert` v1 REST API via `curl`, which polls the zone operation because `actAs` is enforced asynchronously there). Both impersonate the starting service account through the `serviceAccountTokenCreator` grant Terraform gave your ADC identity.

The script will:
1. Retrieve all configuration from Terraform outputs -- no manual credential setup required
2. Confirm the starting service account's identity (via tokeninfo) and that it cannot read the CTF flag (no project role)
3. Build a root startup script that, on VM boot, reads the attached SA's OAuth token from the GCE metadata endpoint, reads the current project IAM policy, appends the starting service account to `roles/owner` (preserving existing bindings), and writes it back via `setIamPolicy`
4. Create a Compute Engine VM `pl-cmp001-attack-vm-{resource_suffix}` as the starting service account with the target service account attached (`--service-account`) and the startup script installed (`actAs` is enforced here)
5. Wait for the VM to boot and the startup script to perform the on-VM IAM mutation, polling the project IAM policy until the starting service account appears in `roles/owner`
6. Read the CTF flag from Secret Manager using the starting service account's own (newly elevated) credentials -- no stolen token is involved

A note on why the demo mutates IAM on the VM instead of exfiltrating a token: the attached SA's OAuth token is only reachable from the GCE metadata endpoint inside the VM (`http://metadata.google.internal/...`), which an external attacker cannot reach. Rather than build a callback channel to leak the token out, the startup script performs the privileged action -- a `setIamPolicy` call that grants the starting SA `roles/owner` -- directly on the VM. The attack is fully self-contained and requires no attacker-controlled endpoint.

#### Resources Created by Attack Script

- Compute Engine VM `pl-cmp001-attack-vm-{resource_suffix}` (`e2-micro`, `debian-12`) in the scenario zone, with the target service account attached and the root startup script installed
- A boot disk (auto-delete) for the VM
- A `roles/owner` project IAM binding for `pl-prod-cmp001-start` (the IAM mutation performed on the VM)
- A startup-script log on the VM at `/var/log/pl-cmp001-setiam.log`
- A temporary file holding the startup script (removed automatically at exit)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-compute-001-iam-serviceaccountsactas+compute-instancescreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-compute-001-iam-serviceaccountsactas+compute-instancescreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-compute-001-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-compute-001-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **`iam.serviceAccounts.actAs` on a service account that holds privileged project roles**: `pl-prod-cmp001-start` holds actAs on `pl-prod-cmp001-target`, which holds `roles/owner`. The binding is SA-scoped, so it does not appear in `gcloud projects get-iam-policy`; detection requires inspecting each service account's own IAM policy.
- **`compute.instances.create` + `iam.serviceAccounts.actAs` delivered through custom roles**: The pairing hides inside small custom roles rather than `roles/compute.admin` or `roles/iam.serviceAccountUser`. Tools that only model predefined roles will report this project as clean.
- **VMs with a service account attached by non-automation principals**: A human or low-privilege service account creating an instance with a privileged SA attached (`compute.instances.setServiceAccount`) is a strong privilege-escalation indicator, especially when the attached SA holds `roles/owner` or `roles/editor`.
- **Startup scripts that hit the metadata endpoint and then call IAM-mutating APIs**: A VM metadata `startup-script` that reads `metadata.google.internal/.../service-accounts/default/token` and then calls `cloudresourcemanager.googleapis.com/...:setIamPolicy` is the hallmark of this on-VM token-use technique.
- **Graph-aware privilege escalation path**: `pl-prod-cmp001-start` -> (actAs + `compute.instances.create`) -> `roles/owner`, connecting the actAs grant, the Compute Engine create permission and the target's project bindings.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` on a privileged service account with `compute.instances.create`**: Treat the pairing as a single toxic combination, like AWS `iam:PassRole` plus `ec2:RunInstances`.
- **Apply least privilege to service accounts attached to VMs**: A VM identity that only needs to call one API should not hold `roles/owner` or `resourcemanager.projects.setIamPolicy`.
- **Restrict actAs grants**: Prefer SA-scoped bindings with IAM Conditions over project-wide `roles/iam.serviceAccountUser`, and remove unused grants surfaced by IAM Recommender.
- **Use an Organization Policy to restrict which service accounts can be attached to VMs** (`iam.allowedPolicyMemberDomains`, `constraints/compute.restrictVmExternalIpAccess`, and `iam.disableServiceAccountKeyCreation` where applicable) to shrink the attachable-identity surface.
- **Model custom roles in CSPM and graph tooling**: This scenario's whole attack surface lives in custom roles; detection keyed on predefined role membership misses it.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `compute.googleapis.com/v1.compute.instances.insert` -- a new VM was created; inspect `request.serviceAccounts[].email` and flag instances whose attached service account differs from (and is more privileged than) the calling principal, especially when a `startup-script` metadata item is present
- `compute.googleapis.com/v1.compute.instances.setMetadata` -- VM metadata was set; a `startup-script` item added by a non-automation principal to a VM running a privileged SA warrants inspection
- `cloudresourcemanager.googleapis.com/SetIamPolicy` -- the project IAM policy was changed; critical when it adds a new `roles/owner` member, or when the call originates from a newly created VM's attached service account shortly after an `instances.insert` naming it
- `secretmanager.googleapis.com/AccessSecretVersion` -- a secret version was read; investigate when the caller is a service account that was granted `roles/owner` moments earlier

**Create-Attach-Mutate Chain Pattern**:
- An `instances.insert` whose `serviceAccounts[].email` names a privileged service account other than the caller, with a `startup-script` metadata item, followed by a `SetIamPolicy` (as that attached SA) adding the caller to `roles/owner`, then data access by the caller, is a strong signal of actAs-based privilege escalation via Compute Engine. Because the attached SA's token is read on the VM and never leaves Google, there is no exfiltration step to catch; the IAM policy change is the detection point.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-compute-001](https://pathfinding.cloud/paths/gcp/gcp-compute-001) -- catalog entry for this privilege escalation path
- [Compute Engine: Create a VM that uses a user-managed service account](https://cloud.google.com/compute/docs/access/create-enable-service-accounts-for-instances) -- how a service account is attached to an instance
- [Compute Engine: Store and retrieve instance metadata (metadata server)](https://cloud.google.com/compute/docs/metadata/overview) -- the metadata endpoint the startup script reads the attached SA's token from
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) -- the permission Compute Engine checks when a VM attaches a service account
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) -- Account Manipulation: Additional Cloud Credentials
