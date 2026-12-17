# Cloud Tasks Queue + Task Create with actAs to Admin (IAM Mutation)

* **Category:** Privilege Escalation
* **Sub-Category:** new-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Create a Cloud Tasks queue and enqueue an HTTP task via `iam.serviceAccounts.actAs` + `cloudtasks.queues.create` + `cloudtasks.tasks.create` whose `oauthToken` runs as a privileged target service account and whose target is `cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy`, so the task grants the starting service account `roles/owner` (an IAM mutation, not token theft)
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-cloudtasks-001
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation
* **MITRE Techniques:** T1098.001 - Account Manipulation: Additional Cloud Credentials, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-ct001-start` service account to the `roles/owner` permissions of the `pl-prod-ct001-target` service account by creating a Cloud Tasks queue and enqueuing an HTTP task that authenticates as the target via `oauthToken` and calls `projects.setIamPolicy` to grant the starting service account `roles/owner`.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct001-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct001-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-ct001-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct001-target@{project_id}.iam.gserviceaccount.com` -- Cloud Tasks enforces actAs at task creation time when a custom service account is specified via `httpRequest.oauthToken.serviceAccountEmail` (the GCP analog of `iam:PassRole`; `actas_required`)
- `cloudtasks.queues.create` on `//cloudtasks.googleapis.com/projects/{project_id}` -- create a new Cloud Tasks queue to dispatch the task from
- `cloudtasks.tasks.create` on `//cloudtasks.googleapis.com/projects/{project_id}` -- enqueue the HTTP task on the queue, the core of the technique

**Helpful** (`pl-prod-ct001-start`):
- `cloudtasks.queues.get` -- read the queue after creation to confirm it is in RUNNING state
- `cloudtasks.tasks.list` -- enumerate tasks on the queue to confirm the attack task was enqueued
- `resourcemanager.projects.getIamPolicy` -- read the project's current IAM policy before constructing the `setIamPolicy` body, so existing bindings are not overwritten
- `resourcemanager.projects.get` -- required by `gcloud tasks queues create` / `create-http-task` only (gcloud-mechanic overhead); not needed with the raw Cloud Tasks v2 REST API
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
plabs enable gcp-cloudtasks-001-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudtasks-001-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct001-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-ct001-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project |
| IAM binding: `roles/owner` on the project granted to `pl-prod-ct001-target` | The privilege the malicious task exercises when it calls `setIamPolicy` as the target |
| Custom role `gcp_cloudtasks_001_sa_actas_min` bound to `pl-prod-ct001-start` on `pl-prod-ct001-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone, which Cloud Tasks checks when a task names it in `oauthToken`. Not visible in `gcloud projects get-iam-policy` |
| Custom role `gcp_cloudtasks_001_ct_create_req` bound to `pl-prod-ct001-start` at the project level | The compute half of the vulnerability: `cloudtasks.queues.create` + `cloudtasks.tasks.create` |
| Custom role `gcp_cloudtasks_001_ct_create_help` bound to `pl-prod-ct001-start` at the project level | The helpful permissions: `cloudtasks.queues.get`, `cloudtasks.tasks.list`, `resourcemanager.projects.{get,getIamPolicy}`, `iam.serviceAccounts.{list,getIamPolicy}` |
| IAM binding: `roles/iam.serviceAccountTokenCreator` on `pl-prod-ct001-start` granted to the deployer identity | Lets the demo impersonate the starting service account without static keys |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-cloudtasks-001-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode (`gcloud tasks queues create` + `gcloud tasks create-http-task`) and `--api-only` (the raw Cloud Tasks v2 REST API via `curl`, with the task body base64-encoded). Both impersonate the starting service account through the `serviceAccountTokenCreator` grant Terraform gave your ADC identity.

The script will:
1. Retrieve all configuration from Terraform outputs -- no manual credential setup required
2. Confirm the starting service account's identity (via tokeninfo) and that it cannot read the CTF flag (no project role)
3. Build the `setIamPolicy` request body by reading the current project IAM policy with your deployer ADC and adding the starting service account to `roles/owner`, preserving existing bindings
4. Create a Cloud Tasks queue `pl-ct001-attack-queue-{resource_suffix}` as the starting service account
5. Enqueue an HTTP task `pl-ct001-attack-task-{resource_suffix}` targeting `https://cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy` with `oauthToken.serviceAccountEmail` set to the target service account (actAs is checked here)
6. Wait for the task to dispatch (immediately — no cron schedule) and poll the project IAM policy until the starting service account appears in `roles/owner`
7. Read the CTF flag from Secret Manager using the starting service account's own (newly elevated) credentials -- no stolen token is involved

A note on why the demo mutates IAM instead of stealing a token: Cloud Tasks' `oauthToken` mechanism only allows task target URIs on `googleapis.com` domains, so the task cannot send anything to an attacker-controlled endpoint, and Cloud Tasks discards the target's HTTP response, so the minted token and any response body never reach the attacker. The value of the task is the action it performs as the target, which here is a `setIamPolicy` call. (Cloud Tasks also supports an `oidcToken` variant that can reach arbitrary HTTPS endpoints — covered by `gcp-cloudtasks-002`'s discussion and the pathfinding.cloud path notes.)

#### Resources Created by Attack Script

- Cloud Tasks queue `pl-ct001-attack-queue-{resource_suffix}` in the scenario region
- An HTTP task `pl-ct001-attack-task-{resource_suffix}` on that queue, authenticating as the target service account
- A `roles/owner` project IAM binding for `pl-prod-ct001-start` (the IAM mutation performed by the task)
- A temporary JSON file holding the `setIamPolicy` body (removed automatically at exit)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-cloudtasks-001-iam-serviceaccountsactas+cloudtasks-queuescreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-cloudtasks-001-iam-serviceaccountsactas+cloudtasks-queuescreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-cloudtasks-001-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudtasks-001-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **`iam.serviceAccounts.actAs` on a service account that holds privileged project roles**: `pl-prod-ct001-start` holds actAs on `pl-prod-ct001-target`, which holds `roles/owner`. The binding is SA-scoped, so it does not appear in `gcloud projects get-iam-policy`; detection requires inspecting each service account's own IAM policy.
- **`cloudtasks.queues.create` + `cloudtasks.tasks.create` + `iam.serviceAccounts.actAs` delivered through custom roles**: The pairing hides inside small custom roles rather than `roles/cloudtasks.admin` or `roles/iam.serviceAccountUser`. Tools that only model predefined roles will report this project as clean.
- **Cloud Tasks API enabled in a project where service accounts hold actAs on privileged identities**: Enabling Cloud Tasks is a force multiplier for actAs grants, because its service agent mints tokens for whichever service account a task names.
- **Graph-aware privilege escalation path**: `pl-prod-ct001-start` -> (actAs + `cloudtasks.queues.create` + `cloudtasks.tasks.create`) -> `roles/owner`, connecting the actAs grant, the Cloud Tasks permissions and the target's project bindings.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` on a privileged service account with Cloud Tasks create permissions**: Treat the pairing as a single toxic combination, like AWS `iam:PassRole` plus a create-with-role permission.
- **Apply least privilege to service accounts that tasks run as**: A task identity that only needs to call one API should not hold `roles/owner` or `resourcemanager.projects.setIamPolicy`.
- **Restrict actAs grants**: Prefer SA-scoped bindings with IAM Conditions over project-wide `roles/iam.serviceAccountUser`, and remove unused grants surfaced by IAM Recommender.
- **Audit queue-level IAM policies**: `cloudtasks.tasks.create` can be granted on an individual queue resource, not just at project level — audit those grants as carefully as project IAM (this is the lower-privilege `gcp-cloudtasks-002` variant).
- **Disable the Cloud Tasks API in projects that do not use it**: Removes the task-creation primitive entirely.
- **Model custom roles in CSPM and graph tooling**: This scenario's whole attack surface lives in custom roles; detection keyed on predefined role membership misses it.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `cloudtasks.googleapis.com/CreateQueue` -- a Cloud Tasks queue was created; a queue created immediately before a task naming a privileged service account is a corroborating signal of the create-queue-then-task chain
- `cloudtasks.googleapis.com/CreateTask` -- an HTTP task was created; inspect `request.task.httpRequest.oauthToken.serviceAccountEmail` and flag tasks whose service account differs from the calling principal, especially when the target URI is an IAM-mutating API such as `cloudresourcemanager.googleapis.com/...:setIamPolicy`
- `cloudresourcemanager.googleapis.com/SetIamPolicy` -- the project IAM policy was changed; critical when it adds a new `roles/owner` member, or when the call comes from the Cloud Tasks service agent (`service-PROJECT_NUMBER@gcp-sa-cloudtasks.iam.gserviceaccount.com`) or the task's service account shortly after a `CreateTask` naming it
- `secretmanager.googleapis.com/AccessSecretVersion` -- a secret version was read; investigate when the caller is a service account that was granted `roles/owner` moments earlier

**Create-Task-Mutate Chain Pattern**:
- A `CreateTask` whose `oauthToken.serviceAccountEmail` names a privileged service account other than the caller, followed shortly by a `SetIamPolicy` adding the caller to `roles/owner`, then data access by the caller, is a strong signal of actAs-based privilege escalation via Cloud Tasks. Because the task's token and response never leave Google, there is no exfiltration step to catch; the IAM policy change is the detection point.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-cloudtasks-001](https://pathfinding.cloud/paths/gcp/gcp-cloudtasks-001) -- catalog entry for this privilege escalation path
- [Cloud Tasks: Configure HTTP target task authentication](https://cloud.google.com/tasks/docs/creating-http-target-tasks#token) -- how `oauthToken` authenticates task requests as a service account
- [Cloud Tasks: tasks.create REST reference](https://cloud.google.com/tasks/docs/reference/rest/v2/projects.locations.queues.tasks/create) -- the HTTP task create API
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) -- the permission Cloud Tasks checks when a task names a service account
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) -- Account Manipulation: Additional Cloud Credentials
