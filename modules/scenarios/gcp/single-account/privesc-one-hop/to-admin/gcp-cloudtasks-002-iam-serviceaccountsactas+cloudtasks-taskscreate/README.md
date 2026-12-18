# Cloud Tasks Task Create on Existing Queue with actAs to Admin (IAM Mutation)

* **Category:** Privilege Escalation
* **Sub-Category:** new-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Enqueue a Cloud Tasks HTTP task on a pre-existing queue via queue-scoped `cloudtasks.tasks.create` + `iam.serviceAccounts.actAs`, with `oauthToken` naming a privileged target service account and the task URI pointing at `cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy`, so the task grants the starting service account `roles/owner` (an IAM mutation, not token theft)
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-cloudtasks-002
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation
* **MITRE Techniques:** T1098.001 - Account Manipulation: Additional Cloud Credentials, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-ct002-start` service account to the `roles/owner` permissions of the `pl-prod-ct002-target` service account by enqueuing a Cloud Tasks HTTP task on an existing queue that authenticates as the target via `oauthToken` and calls `projects.setIamPolicy` to grant the starting service account `roles/owner`.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct002-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct002-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-ct002-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct002-target@{project_id}.iam.gserviceaccount.com` -- Cloud Tasks enforces actAs at task creation time when a custom service account is named via `httpRequest.oauthToken.serviceAccountEmail` (the GCP analog of `iam:PassRole`; `actas_required`)
- `cloudtasks.tasks.create` on `//cloudtasks.googleapis.com/projects/{project_id}/locations/{region}/queues/pl-prod-ct002-queue` -- enqueue the HTTP task on the pre-existing queue, the core of the technique; granted on the queue RESOURCE (queue-scoped), so no project-level Cloud Tasks role and no `cloudtasks.queues.create` is required

**Helpful** (`pl-prod-ct002-start`):
- `cloudtasks.queues.list` -- enumerate existing Cloud Tasks queues to find one the attacker can enqueue tasks on
- `cloudtasks.queues.get` -- read the target queue's configuration and confirm it is RUNNING before enqueuing
- `cloudtasks.tasks.list` -- enumerate tasks on the queue to confirm the attack task was enqueued
- `resourcemanager.projects.getIamPolicy` -- read the project's current IAM policy before constructing the `setIamPolicy` body, so existing bindings are not overwritten
- `resourcemanager.projects.get` -- required by `gcloud tasks create-http-task` only: gcloud resolves the project before enqueuing; not needed with the raw Cloud Tasks v2 REST API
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
plabs enable gcp-cloudtasks-002-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudtasks-002-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct002-start@{project_id}.iam.gserviceaccount.com` | Starting service account; its only project-level role is the recon-only helpful custom role (no privilege-bearing project-level grant) |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct002-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project |
| `//cloudtasks.googleapis.com/projects/{project_id}/locations/{region}/queues/pl-prod-ct002-queue` | Pre-existing Cloud Tasks queue (Terraform-managed); the attacker enqueues the malicious task on this queue rather than creating its own |
| IAM binding: `roles/owner` on the project granted to `pl-prod-ct002-target` | The privilege the malicious task exercises when it calls `setIamPolicy` as the target |
| Custom role `gcp_cloudtasks_002_sa_actas_min` bound to `pl-prod-ct002-start` on `pl-prod-ct002-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone, which Cloud Tasks checks when a task names it in `oauthToken`. Not visible in `gcloud projects get-iam-policy` |
| Custom role `gcp_cloudtasks_002_task_create_req` bound to `pl-prod-ct002-start` on the `pl-prod-ct002-queue` resource (queue-scoped) | The compute half of the vulnerability: `cloudtasks.tasks.create`, granted at the queue resource level rather than project-wide. Not visible in `gcloud projects get-iam-policy`; must be read from the queue's own IAM policy |
| Custom role `gcp_cloudtasks_002_help` bound to `pl-prod-ct002-start` at the project level | The helpful permissions: `cloudtasks.queues.{list,get}`, `cloudtasks.tasks.list`, `resourcemanager.projects.{get,getIamPolicy}`, `iam.serviceAccounts.{list,getIamPolicy}` |
| IAM binding: `roles/iam.serviceAccountTokenCreator` on `pl-prod-ct002-start` granted to the deployer identity | Lets the demo impersonate the starting service account without static keys |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-cloudtasks-002-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode (`gcloud tasks create-http-task`) and `--api-only` (the raw Cloud Tasks v2 REST API via `curl`, with the task body base64-encoded). Both impersonate the starting service account through the `serviceAccountTokenCreator` grant Terraform gave your ADC identity.

The script will:
1. Retrieve all configuration from Terraform outputs -- no manual credential setup required
2. Confirm the starting service account's identity (via tokeninfo) and that it cannot read the CTF flag (no project role)
3. Confirm the pre-existing Cloud Tasks queue `pl-prod-ct002-queue` is present and RUNNING (the attacker does not create a queue -- this is the key difference from gcp-cloudtasks-001)
4. Build the `setIamPolicy` request body by reading the current project IAM policy with your deployer ADC and adding the starting service account to `roles/owner`, preserving existing bindings
5. Enqueue a Cloud Tasks HTTP task `pl-ct002-attack-task-{resource_suffix}` on the existing queue as the starting service account, targeting `https://cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy` with `oauthToken.serviceAccountEmail` set to the target service account (actAs is checked here)
6. Wait for the task to dispatch (immediately, no cron schedule) and poll the project IAM policy until the starting service account appears in `roles/owner`
7. Read the CTF flag from Secret Manager using the starting service account's own (newly elevated) credentials -- no stolen token is involved

A note on why the demo mutates IAM instead of stealing a token: Cloud Tasks' `oauthToken` mechanism only allows task target URIs on `googleapis.com` domains, so the task cannot send anything to an attacker-controlled endpoint, and Cloud Tasks discards the target's HTTP response, so the minted token and any response body never reach the attacker. The value of the task is the action it performs as the target, which here is a `setIamPolicy` call.

#### Resources Created by Attack Script

- Cloud Tasks HTTP task `pl-ct002-attack-task-{resource_suffix}` enqueued on the existing queue `pl-prod-ct002-queue`, authenticating as the target service account
- A `roles/owner` project IAM binding for `pl-prod-ct002-start` (the IAM mutation performed by the task)
- A temporary JSON file holding the `setIamPolicy` body (removed automatically at exit)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-cloudtasks-002-iam-serviceaccountsactas+cloudtasks-taskscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-cloudtasks-002-iam-serviceaccountsactas+cloudtasks-taskscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-cloudtasks-002-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudtasks-002-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **`iam.serviceAccounts.actAs` on a service account that holds privileged project roles**: `pl-prod-ct002-start` holds actAs on `pl-prod-ct002-target`, which holds `roles/owner`. The binding is SA-scoped, so it does not appear in `gcloud projects get-iam-policy`; detection requires inspecting each service account's own IAM policy.
- **Queue-scoped `cloudtasks.tasks.create` combined with `iam.serviceAccounts.actAs`**: This is the defining difference from gcp-cloudtasks-001. The Cloud Tasks permission is granted on a single queue resource, not at the project level, so a CSPM that only models project-level IAM bindings will miss it entirely. Detection requires enumerating resource-level IAM policies (queue-level `getIamPolicy`) just as it would project-level policy.
- **`cloudtasks.tasks.create` + `iam.serviceAccounts.actAs` delivered through custom roles**: The pairing hides inside small custom roles rather than `roles/cloudtasks.enqueuer` + `roles/iam.serviceAccountUser`. Tools that only model predefined roles will report this project as clean.
- **Cloud Tasks API enabled in a project where service accounts hold actAs on privileged identities**: Enabling Cloud Tasks is a force multiplier for actAs grants, because its service agent mints tokens for whichever service account a task names, and a task dispatches immediately without any schedule.
- **Graph-aware privilege escalation path**: `pl-prod-ct002-start` -> (actAs + queue-scoped `cloudtasks.tasks.create`) -> `roles/owner`, connecting the actAs grant, the resource-level Cloud Tasks permission and the target's project bindings.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` on a privileged service account with any `cloudtasks.tasks.create` grant, including queue-scoped ones**: Treat the pairing as a single toxic combination, like AWS `iam:PassRole` plus a create-with-role permission.
- **Audit resource-level IAM, not just project-level IAM**: Queue-scoped (and other resource-scoped) bindings grant real capabilities but are invisible to project-level policy reviews. Include `cloudtasks.queues.getIamPolicy` output in posture scans.
- **Apply least privilege to service accounts that tasks run as**: A task identity that only needs to call one API should not hold `roles/owner` or `resourcemanager.projects.setIamPolicy`.
- **Restrict actAs grants**: Prefer SA-scoped bindings with IAM Conditions over project-wide `roles/iam.serviceAccountUser`, and remove unused grants surfaced by IAM Recommender.
- **Disable the Cloud Tasks API in projects that do not use it**: Removes the task-enqueue primitive entirely.
- **Model custom roles and resource-level bindings in CSPM and graph tooling**: This scenario's whole attack surface lives in custom roles bound at the queue and SA level; detection keyed on predefined project-level role membership misses it.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `cloudtasks.googleapis.com/CreateTask` -- a Cloud Tasks task was created; inspect `request.task.httpRequest.oauthToken.serviceAccountEmail` and flag tasks whose service account differs from the calling principal, especially when the target URI is an IAM-mutating API such as `cloudresourcemanager.googleapis.com/...:setIamPolicy`. The task dispatches immediately, so there is no separate run event to correlate against
- `cloudresourcemanager.googleapis.com/SetIamPolicy` -- the project IAM policy was changed; critical when it adds a new `roles/owner` member, or when the call comes from the Cloud Tasks service agent (`service-PROJECT_NUMBER@gcp-sa-cloudtasks.iam.gserviceaccount.com`) or the task's service account shortly after a `CreateTask` naming it
- `secretmanager.googleapis.com/AccessSecretVersion` -- a secret version was read; investigate when the caller is a service account that was granted `roles/owner` moments earlier

**Create-Mutate Chain Pattern**:
- A `CreateTask` whose `oauthToken.serviceAccountEmail` names a privileged service account other than the caller, followed shortly by a `SetIamPolicy` adding the caller to `roles/owner`, then data access by the caller, is a strong signal of actAs-based privilege escalation via Cloud Tasks. Because the task's token and response never leave Google, there is no exfiltration step to catch; the IAM policy change is the detection point. Cloud Tasks needs no force-run, so the chain is shorter than the Cloud Scheduler equivalent.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-cloudtasks-002](https://pathfinding.cloud/paths/gcp/gcp-cloudtasks-002) -- catalog entry for this privilege escalation path
- [Cloud Tasks: Use HTTP target tasks with authentication tokens](https://cloud.google.com/tasks/docs/creating-http-target-tasks#sa) -- how `oauthToken` authenticates task requests as a service account
- [Cloud Tasks: Resource-level IAM](https://cloud.google.com/tasks/docs/reference-access-control) -- queue-scoped permissions such as `cloudtasks.tasks.create`
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) -- the permission Cloud Tasks checks when a task names a service account
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) -- Account Manipulation: Additional Cloud Credentials
