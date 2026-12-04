# Cloud Scheduler Job Create with actAs to Admin (IAM Mutation)

* **Category:** Privilege Escalation
* **Sub-Category:** new-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Create a Cloud Scheduler HTTP job via `iam.serviceAccounts.actAs` + `cloudscheduler.jobs.create` whose `oauthToken` runs as a privileged target service account and whose target is `cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy`, so the job grants the starting service account `roles/owner` (an IAM mutation, not token theft)
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-cloudscheduler-001
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation
* **MITRE Techniques:** T1098.001 - Account Manipulation: Additional Cloud Credentials, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cs001-start` service account to the `roles/owner` permissions of the `pl-prod-cs001-target` service account by creating a Cloud Scheduler HTTP job that authenticates as the target via `oauthToken` and calls `projects.setIamPolicy` to grant the starting service account `roles/owner`.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs001-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs001-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-cs001-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs001-target@{project_id}.iam.gserviceaccount.com` -- Cloud Scheduler enforces actAs at job creation time when a custom service account is specified via `httpTarget.oauthToken.serviceAccountEmail` (the GCP analog of `iam:PassRole`; `actas_required`)
- `cloudscheduler.jobs.create` on `//cloudscheduler.googleapis.com/projects/{project_id}` -- create a new Cloud Scheduler job, the core of the technique

**Helpful** (`pl-prod-cs001-start`):
- `cloudscheduler.jobs.get` -- read the job after creation to verify it was configured correctly
- `cloudscheduler.jobs.list` -- enumerate Cloud Scheduler jobs in the project
- `cloudscheduler.jobs.run` -- force-trigger the job immediately without waiting for the cron schedule
- `resourcemanager.projects.getIamPolicy` -- read the project's current IAM policy before constructing the `setIamPolicy` body, so existing bindings are not overwritten
- `resourcemanager.projects.get` -- required by `gcloud scheduler jobs create` only (gcloud-mechanic overhead); not needed with the raw Cloud Scheduler v1 REST API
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
plabs enable gcp-cloudscheduler-001-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudscheduler-001-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs001-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs001-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cs001-target` | The privilege the malicious job exercises when it calls `setIamPolicy` as the target |
| Custom role `gcp_cloudscheduler_001_sa_actas_min` bound to `pl-prod-cs001-start` on `pl-prod-cs001-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone, which Cloud Scheduler checks when a job names it in `oauthToken`. Not visible in `gcloud projects get-iam-policy` |
| Custom role `gcp_cloudscheduler_001_cs_create_req` bound to `pl-prod-cs001-start` at the project level | The compute half of the vulnerability: `cloudscheduler.jobs.create` |
| Custom role `gcp_cloudscheduler_001_cs_create_help` bound to `pl-prod-cs001-start` at the project level | The helpful permissions: `cloudscheduler.jobs.{get,list,run}`, `resourcemanager.projects.{get,getIamPolicy}`, `iam.serviceAccounts.{list,getIamPolicy}` |
| IAM binding: `roles/iam.serviceAccountTokenCreator` on `pl-prod-cs001-start` granted to the deployer identity | Lets the demo impersonate the starting service account without static keys |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-cloudscheduler-001-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode (`gcloud scheduler jobs create http`) and `--api-only` (the raw Cloud Scheduler v1 REST API via `curl`, with the job body base64-encoded). Both impersonate the starting service account through the `serviceAccountTokenCreator` grant Terraform gave your ADC identity.

The script will:
1. Retrieve all configuration from Terraform outputs -- no manual credential setup required
2. Confirm the starting service account's identity (via tokeninfo) and that it cannot read the CTF flag (no project role)
3. Build the `setIamPolicy` request body by reading the current project IAM policy with your deployer ADC and adding the starting service account to `roles/owner`, preserving existing bindings
4. Create a Cloud Scheduler HTTP job `pl-cs001-attack-{resource_suffix}` as the starting service account, targeting `https://cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy` with `oauthToken.serviceAccountEmail` set to the target service account (actAs is checked here)
5. Force-trigger the job immediately instead of waiting for its one-minute schedule
6. Poll the project IAM policy until the starting service account appears in `roles/owner`
7. Read the CTF flag from Secret Manager using the starting service account's own (newly elevated) credentials -- no stolen token is involved

A note on why the demo mutates IAM instead of stealing a token: Cloud Scheduler's `oauthToken` mechanism only allows job target URIs on `googleapis.com` domains, so the job cannot send anything to an attacker-controlled endpoint, and Cloud Scheduler discards the target's HTTP response, so the minted token and any response body (even from `secretmanager.googleapis.com`) never reach the attacker. The value of the job is the action it performs as the target, which here is a `setIamPolicy` call.

#### Resources Created by Attack Script

- Cloud Scheduler job `pl-cs001-attack-{resource_suffix}` in the scenario region, scheduled every minute and authenticating as the target service account
- A `roles/owner` project IAM binding for `pl-prod-cs001-start` (the IAM mutation performed by the job)
- A temporary JSON file holding the `setIamPolicy` body (removed automatically at exit)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-cloudscheduler-001-iam-serviceaccountsactas+cloudscheduler-jobscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-cloudscheduler-001-iam-serviceaccountsactas+cloudscheduler-jobscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-cloudscheduler-001-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudscheduler-001-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **`iam.serviceAccounts.actAs` on a service account that holds privileged project roles**: `pl-prod-cs001-start` holds actAs on `pl-prod-cs001-target`, which holds `roles/owner`. The binding is SA-scoped, so it does not appear in `gcloud projects get-iam-policy`; detection requires inspecting each service account's own IAM policy.
- **`cloudscheduler.jobs.create` + `iam.serviceAccounts.actAs` delivered through custom roles**: The pairing hides inside small custom roles rather than `roles/cloudscheduler.admin` or `roles/iam.serviceAccountUser`. Tools that only model predefined roles will report this project as clean.
- **Cloud Scheduler API enabled in a project where service accounts hold actAs on privileged identities**: Enabling Cloud Scheduler is a force multiplier for actAs grants, because its service agent mints tokens for whichever service account a job names.
- **Graph-aware privilege escalation path**: `pl-prod-cs001-start` -> (actAs + `cloudscheduler.jobs.create`) -> `roles/owner`, connecting the actAs grant, the Cloud Scheduler permission and the target's project bindings.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` on a privileged service account with `cloudscheduler.jobs.create`**: Treat the pairing as a single toxic combination, like AWS `iam:PassRole` plus a create-with-role permission.
- **Apply least privilege to service accounts that scheduled jobs run as**: A job identity that only needs to call one API should not hold `roles/owner` or `resourcemanager.projects.setIamPolicy`.
- **Restrict actAs grants**: Prefer SA-scoped bindings with IAM Conditions over project-wide `roles/iam.serviceAccountUser`, and remove unused grants surfaced by IAM Recommender.
- **Disable the Cloud Scheduler API in projects that do not use it**: Removes the job-creation primitive entirely.
- **Model custom roles in CSPM and graph tooling**: This scenario's whole attack surface lives in custom roles; detection keyed on predefined role membership misses it.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `cloudscheduler.googleapis.com/CreateJob` -- a Cloud Scheduler job was created; inspect `request.job.httpTarget.oauthToken.serviceAccountEmail` and flag jobs whose service account differs from the calling principal, especially when the target URI is an IAM-mutating API such as `cloudresourcemanager.googleapis.com/...:setIamPolicy`
- `cloudscheduler.googleapis.com/RunJob` -- a job was force-run right after creation by the same caller; a corroborating signal of the create-then-trigger chain
- `cloudresourcemanager.googleapis.com/SetIamPolicy` -- the project IAM policy was changed; critical when it adds a new `roles/owner` member, or when the call comes from the Cloud Scheduler service agent (`service-PROJECT_NUMBER@gcp-sa-cloudscheduler.iam.gserviceaccount.com`) or the job's service account shortly after a `CreateJob` naming it
- `secretmanager.googleapis.com/AccessSecretVersion` -- a secret version was read; investigate when the caller is a service account that was granted `roles/owner` moments earlier

**Create-Trigger-Mutate Chain Pattern**:
- A `CreateJob` whose `oauthToken.serviceAccountEmail` names a privileged service account other than the caller, followed by `RunJob`, then a `SetIamPolicy` adding the caller to `roles/owner`, then data access by the caller, is a strong signal of actAs-based privilege escalation via Cloud Scheduler. Because the job's token and response never leave Google, there is no exfiltration step to catch; the IAM policy change is the detection point.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-cloudscheduler-001](https://pathfinding.cloud/paths/gcp/gcp-cloudscheduler-001) -- catalog entry for this privilege escalation path
- [Cloud Scheduler: Use authentication with HTTP targets](https://cloud.google.com/scheduler/docs/http-target-auth) -- how `oauthToken` authenticates job requests as a service account
- [Cloud Scheduler: Configure cron job schedules](https://cloud.google.com/scheduler/docs/configuring/cron-job-schedules) -- job schedule configuration
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) -- the permission Cloud Scheduler checks when a job names a service account
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) -- Account Manipulation: Additional Cloud Credentials
