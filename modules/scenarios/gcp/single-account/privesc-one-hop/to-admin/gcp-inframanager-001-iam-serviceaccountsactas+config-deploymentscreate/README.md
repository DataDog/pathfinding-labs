# Infrastructure Manager Deployment Create with actAs to Admin (Cloud Build IMDS)

* **Category:** Privilege Escalation
* **Sub-Category:** new-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Create an Infrastructure Manager (Config v1) deployment via `iam.serviceAccounts.actAs` + `config.deployments.create` that runs attacker-staged Terraform in a Google-managed Cloud Build container authenticated as a privileged target service account; a `local-exec` provisioner reads the target SA's OAuth token from the Cloud Build metadata endpoint and calls `projects.setIamPolicy` as the target to grant the starting service account `roles/owner` (an on-container IAM mutation, not token exfiltration)
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-inframanager-001
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation
* **MITRE Techniques:** T1098.001 - Account Manipulation: Additional Cloud Credentials, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-im001-start` service account to the `roles/owner` permissions of the `pl-prod-im001-target` service account by creating an Infrastructure Manager deployment that runs attacker-staged Terraform as the target service account and mutates the project's IAM policy to grant the starting service account `roles/owner`.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-im001-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-im001-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-im001-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-im001-target@{project_id}.iam.gserviceaccount.com` -- Infrastructure Manager enforces actAs at deployment creation when `--service-account` names the target SA; the IM service agent also performs its own actAs check when launching Cloud Build (the GCP analog of AWS `iam:PassRole`; `actas_required`)
- `config.deployments.create` on `//config.googleapis.com/projects/{project_id}` -- create the Infrastructure Manager deployment that runs attacker-staged Terraform as the target service account, the core of the technique

**Helpful** (`pl-prod-im001-start`):
- `config.deployments.get` -- poll the deployment status to confirm the revision reached `ACTIVE` (transitions through `CREATING`/`IN_PROGRESS`)
- `config.deployments.list` -- enumerate existing Infrastructure Manager deployments in the project
- `resourcemanager.projects.getIamPolicy` -- read the project's current IAM policy so the on-container `setIamPolicy` preserves existing bindings
- `resourcemanager.projects.get` -- required by `gcloud infra-manager deployments apply` only: gcloud always calls Projects.Get before submitting; not needed with the raw Config v1 REST API
- `iam.serviceAccounts.list` -- enumerate service accounts in the project to identify privileged actAs targets
- `iam.serviceAccounts.getIamPolicy` -- check whether the IM service agent already holds actAs on the target SA before attempting the deployment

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
plabs enable gcp-inframanager-001-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-inframanager-001-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-im001-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-im001-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project |
| IAM binding: `roles/owner` on the project granted to `pl-prod-im001-target` | The privilege the on-container provisioner exercises when it calls `setIamPolicy` as the target |
| Custom role `gcp_inframanager_001_sa_actas_min` bound to `pl-prod-im001-start` on `pl-prod-im001-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone, which Infrastructure Manager checks when a deployment names it. Not visible in `gcloud projects get-iam-policy` |
| Custom role `gcp_inframanager_001_req` bound to `pl-prod-im001-start` at the project level | The compute half of the vulnerability: `config.deployments.create` |
| Custom role `gcp_inframanager_001_help` bound to `pl-prod-im001-start` at the project level | The helpful permissions: `config.deployments.{get,list}`, `resourcemanager.projects.{get,getIamPolicy}`, `iam.serviceAccounts.{list,getIamPolicy}` |
| IAM binding: `iam.serviceAccounts.actAs` (via `gcp_inframanager_001_sa_actas_min`) on `pl-prod-im001-target` granted to the IM service agent `service-{project_number}@gcp-sa-config.iam.gserviceaccount.com` | **Lab prerequisite** (not an attacker permission): the Infrastructure Manager service agent must hold actAs on the target SA so it can launch the Cloud Build worker as the target |
| Custom role `gcp_inframanager_001_tgt_state` bound to `pl-prod-im001-target` at the project level | **Lab prerequisite**: `config.deployments.getState/updateState/getLock` for the IM state-backend sidecar, which runs as the target SA |
| GCS bucket `pl-im001-src-{project_id}-{resource_suffix}` | Source bucket where the attacker stages the malicious Terraform blueprint (the IM deployment's `gcsSource`) |
| GCS bucket `pl-im001-art-{project_id}-{resource_suffix}` | Artifacts bucket where Infrastructure Manager writes deployment artifacts/state |
| IAM binding: `roles/storage.admin` on the artifacts bucket granted to `pl-prod-im001-target` | **Lab prerequisite**: IM pre-validates artifacts-bucket access (including `storage.buckets.get`) as the target SA |
| IAM binding: `roles/iam.serviceAccountTokenCreator` on `pl-prod-im001-start` granted to the deployer identity | Lets the demo impersonate the starting service account without static keys |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-inframanager-001-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode (`gcloud infra-manager deployments apply`) and `--api-only` (the raw Config v1 `deployments.create` REST API via `curl`, polling the returned long-running operation). Both impersonate the starting service account through the `serviceAccountTokenCreator` grant Terraform gave your ADC identity.

The script will:
1. Retrieve all configuration from Terraform outputs -- no manual credential setup required
2. Confirm the starting service account's identity (via tokeninfo) and that it cannot read the CTF flag (no project role)
3. Build an attacker Terraform blueprint whose single `null_resource` has a `local-exec` provisioner -- the provisioner runs inside the Cloud Build container at apply time, reads the target SA's OAuth token from the GCE metadata endpoint, reads the current project IAM policy, appends the starting service account to `roles/owner` (preserving existing bindings), and calls `projects.setIamPolicy`
4. Stage the blueprint in the GCS source bucket as your deployer ADC (lab staging)
5. Create the Infrastructure Manager deployment `pl-im001-pwn-{resource_suffix}` as the starting service account, pinned to run as the target service account via `--service-account` (actAs is checked here and again when the IM service agent launches Cloud Build)
6. Poll the deployment state until it reaches `ACTIVE` -- by which point the Cloud Build `terraform apply` has fired the on-container `setIamPolicy`
7. Confirm the starting service account now appears in `roles/owner`
8. Read the CTF flag from Secret Manager using the starting service account's own (newly elevated) credentials -- no stolen token is involved

A note on why the demo mutates IAM instead of stealing a token: the target SA's OAuth token is read from the Cloud Build container's metadata endpoint, which is reachable only from inside the container and is never exposed to the attacker. Because the IAM mutation happens on-container, there is no attacker-controlled callback endpoint and the attack is fully self-contained. The starting service account ends up with `roles/owner` and reads the flag with its own credentials.

#### Resources Created by Attack Script

- Infrastructure Manager deployment `pl-im001-pwn-{resource_suffix}` in the scenario region, running as the target service account
- A Cloud Build run (launched by Infrastructure Manager) that executes the attacker Terraform blueprint as the target service account
- An object `tf-poc/main.tf` staged in the GCS source bucket
- A `roles/owner` project IAM binding for `pl-prod-im001-start` (the on-container IAM mutation performed by the provisioner)
- A temporary directory holding the attacker Terraform config (removed automatically at exit)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-inframanager-001-iam-serviceaccountsactas+config-deploymentscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-inframanager-001-iam-serviceaccountsactas+config-deploymentscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-inframanager-001-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-inframanager-001-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **`iam.serviceAccounts.actAs` on a service account that holds privileged project roles**: `pl-prod-im001-start` holds actAs on `pl-prod-im001-target`, which holds `roles/owner`. The binding is SA-scoped, so it does not appear in `gcloud projects get-iam-policy`; detection requires inspecting each service account's own IAM policy.
- **`config.deployments.create` + `iam.serviceAccounts.actAs` delivered through custom roles**: The pairing hides inside small custom roles rather than `roles/config.admin` or `roles/iam.serviceAccountUser`. Tools that only model predefined roles will report this project as clean.
- **Infrastructure Manager deployments that run Terraform as a privileged service account**: A deployment whose `serviceAccount` holds `roles/owner` (or `resourcemanager.projects.setIamPolicy`) can run arbitrary attacker-supplied Terraform -- including `local-exec` provisioners -- with that identity's full privilege.
- **Infrastructure Manager deployments referencing external `gs://` source buckets**: A blueprint pulled from a bucket the caller controls is attacker-supplied code executing as the deployment's service account.
- **Graph-aware privilege escalation path**: `pl-prod-im001-start` -> (actAs + `config.deployments.create`) -> `roles/owner`, connecting the actAs grant, the Infrastructure Manager permission and the target's project bindings.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` on a privileged service account with `config.deployments.create`**: Treat the pairing as a single toxic combination, like AWS `iam:PassRole` plus a create-with-role permission.
- **Apply least privilege to the service accounts Infrastructure Manager deployments run as**: A deployment identity should hold only the permissions its Terraform legitimately needs, never `roles/owner` or `resourcemanager.projects.setIamPolicy`.
- **Restrict actAs grants**: Prefer SA-scoped bindings with IAM Conditions over project-wide `roles/iam.serviceAccountUser`, and remove unused grants surfaced by IAM Recommender.
- **Constrain blueprint sources and forbid `local-exec`**: Pin Infrastructure Manager deployments to reviewed, version-controlled source buckets you own, and review blueprints for `local-exec`/`external` provisioners that reach the Cloud Build metadata endpoint.
- **Disable the Infrastructure Manager (Config) API in projects that do not use it**: Removes the deployment-creation primitive entirely.
- **Model custom roles in CSPM and graph tooling**: This scenario's whole attack surface lives in custom roles; detection keyed on predefined role membership misses it.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `config.googleapis.com/CreateDeployment` -- an Infrastructure Manager deployment was created; inspect the `serviceAccount` field and flag deployments whose service account differs from the calling principal, especially when the blueprint's `terraformBlueprint.gcsSource` points at an externally controlled bucket
- `cloudbuild.googleapis.com/CreateBuild` -- Infrastructure Manager launches a Cloud Build to run the blueprint; flag builds running as a privileged service account that the triggering caller does not otherwise control
- `cloudresourcemanager.googleapis.com/SetIamPolicy` -- the project IAM policy was changed; critical when it adds a new `roles/owner` member, or when the call comes from a service account shortly after a `CreateDeployment` that named it
- `secretmanager.googleapis.com/AccessSecretVersion` -- a secret version was read; investigate when the caller is a service account that was granted `roles/owner` moments earlier

**Create-Deploy-Mutate Chain Pattern**:
- A `CreateDeployment` whose `serviceAccount` names a privileged service account other than the caller, followed by a Cloud Build `CreateBuild` as that SA, then a `SetIamPolicy` adding the original caller to `roles/owner`, then data access by that caller, is a strong signal of actAs-based privilege escalation via Infrastructure Manager. Because the token stays inside the Cloud Build container, there is no exfiltration step to catch; the IAM policy change is the detection point.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-inframanager-001](https://pathfinding.cloud/paths/gcp/gcp-inframanager-001) -- catalog entry for this privilege escalation path
- [Infrastructure Manager documentation](https://cloud.google.com/infrastructure-manager/docs) -- how deployments run Terraform in a Google-managed Cloud Build environment as a configured service account
- [Infrastructure Manager: configure a service account](https://cloud.google.com/infrastructure-manager/docs/configure-service-account) -- the `--service-account` the deployment's Terraform runs as, and the actAs check it triggers
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) -- the permission Infrastructure Manager checks when a deployment names a service account
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) -- Account Manipulation: Additional Cloud Credentials
