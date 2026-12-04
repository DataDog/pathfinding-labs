# Cloud Scheduler Job Update with actAs to Admin (Existing Job Hijack)

* **Category:** Privilege Escalation
* **Sub-Category:** existing-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Hijack an existing Cloud Scheduler job that already runs as a privileged target service account via `oauthToken` by rewriting its `httpTarget` with `iam.serviceAccounts.actAs` + `cloudscheduler.jobs.get` + `cloudscheduler.jobs.update`, so that when it fires it calls `projects.setIamPolicy` as the target and grants the starting service account `roles/owner`
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-cloudscheduler-002
* **MITRE Tactics:** TA0004 - Privilege Escalation
* **MITRE Techniques:** T1098.001 - Account Manipulation: Additional Cloud Credentials, T1078.004 - Valid Accounts: Cloud Accounts
* **CTF Flag Location:** secret-manager

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cs002-start` service account to the `pl-prod-cs002-target` service account by updating the existing `pl-cs002-victim-job-{suffix}` Cloud Scheduler job, which already runs as the target via `oauthToken`, so that it calls `projects.setIamPolicy` as the target and grants you `roles/owner` on the project.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs002-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs002-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-cs002-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs002-target@{project_id}.iam.gserviceaccount.com` -- Cloud Scheduler enforces actAs at job update time when `oauthToken.serviceAccountEmail` is set, the same check as job creation (`actas_required`, the GCP analog of `iam:PassRole`)
- `cloudscheduler.jobs.get` on `//cloudscheduler.googleapis.com/projects/{project_id}` -- read the victim job before updating it (the PATCH update needs the current job state)
- `cloudscheduler.jobs.update` on `//cloudscheduler.googleapis.com/projects/{project_id}` -- replace the victim job's `httpTarget` with the `setIamPolicy` call, the core of the existing-actas technique

**Helpful** (`pl-prod-cs002-start`):
- `cloudscheduler.jobs.list` -- enumerate Cloud Scheduler jobs to find ones whose `oauthToken` service account is a privileged identity
- `cloudscheduler.jobs.run` -- force-trigger the updated job immediately instead of waiting for its schedule (the victim job only fires once a year, `0 0 1 1 *`)
- `resourcemanager.projects.getIamPolicy` -- read the current project IAM policy to build the `setIamPolicy` body without overwriting existing bindings
- `resourcemanager.projects.get` -- required by `gcloud scheduler jobs update` only (gcloud-mechanic overhead), not by the technique itself
- `iam.serviceAccounts.list` -- enumerate service accounts in the project to identify jobs with privileged `oauthToken` service accounts
- `iam.serviceAccounts.getIamPolicy` -- inspect service account IAM policies to find accounts on which the attacker holds actAs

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
plabs enable gcp-cloudscheduler-002-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudscheduler-002-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs002-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level role of its own |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cs002-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project |
| `//cloudscheduler.googleapis.com/projects/{project_id}/locations/{region}/jobs/pl-cs002-victim-job-{suffix}` | Pre-existing victim Cloud Scheduler job the attacker hijacks. A benign annual (`0 0 1 1 *`) `GET` to `https://cloudresourcemanager.googleapis.com/v1/projects/{project_id}` that runs as `pl-prod-cs002-target` via `httpTarget.oauthToken`. Unlike the create variant (gcp-cloudscheduler-001), no new job is needed: the privileged identity is already bound to this job |
| Custom role `gcp_cloudscheduler_002_sa_actas_min` bound to `pl-prod-cs002-start` on `pl-prod-cs002-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone. Because it is SA-scoped, it does not appear in `gcloud projects get-iam-policy` |
| Custom role `gcp_cloudscheduler_002_cs_update_req` bound to `pl-prod-cs002-start` at the project level | The scheduler half of the vulnerability: `cloudscheduler.jobs.get` and `cloudscheduler.jobs.update` |
| Custom role `gcp_cloudscheduler_002_cs_update_help` bound to `pl-prod-cs002-start` at the project level | The helpful permissions: `cloudscheduler.jobs.list`, `cloudscheduler.jobs.run`, `iam.serviceAccounts.list`, `iam.serviceAccounts.getIamPolicy`, `resourcemanager.projects.get`, `resourcemanager.projects.getIamPolicy` |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cs002-target` | The privilege that makes a job running as the target service account valuable |
| IAM binding: `roles/iam.serviceAccountTokenCreator` on `pl-prod-cs002-start` granted to the deploying identity | Lets the demo impersonate the starting service account without static keys |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-cloudscheduler-002-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode and `--api-only`, which performs the job update (`PATCH ...?updateMask=httpTarget`) and the force-run (`:run`) with raw Cloud Scheduler REST calls via `curl`.

The script will:
1. Retrieve the scenario configuration from Terraform outputs and confirm your active `gcloud` account matches the deployer
2. Confirm the starting service account's identity (via tokeninfo) and that it cannot yet read the CTF flag
3. List Cloud Scheduler jobs as the starting service account and find the ones whose `httpTarget.oauthToken.serviceAccountEmail` is the target service account
4. Describe the victim job to read its current URI, `oauthToken` service account and schedule
5. Read the current project IAM policy (with your deployer ADC) and build a `setIamPolicy` body that adds the starting service account to `roles/owner` while keeping existing bindings
6. Update the victim job's `httpTarget` to `POST` that body to `https://cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy`, leaving the `oauthToken` service account as the target; actAs on the target is checked on this update
7. Force-run the updated job; the Cloud Scheduler service agent mints a token for the target service account and sends the request as it
8. Poll the project IAM policy until the starting service account appears in `roles/owner`
9. Read the CTF flag from Secret Manager using the starting service account's own, newly elevated credentials

Cloud Scheduler only allows job targets on `googleapis.com` domains, and it never returns the job's HTTP response to the caller: it fires the request and discards the response, so even a job pointed at `secretmanager.googleapis.com` would not reveal the secret. The attack's value is therefore the IAM mutation, not token theft or data exfiltration through the job response.

#### Resources Created by Attack Script

- A modified `httpTarget` on the existing victim job `pl-cs002-victim-job-{suffix}` (`POST` to `setIamPolicy` with the policy body), restored to its Terraform-managed state by `cleanup_attack.sh` via a targeted `terraform apply`
- A `roles/owner` binding on the project for `pl-prod-cs002-start`, added by the job's `setIamPolicy` call (removed by `cleanup_attack.sh`)
- Temporary files holding the `setIamPolicy` body and the original job JSON (removed automatically at exit)
- `.demo_active` and `.original_job_json` marker files

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-cloudscheduler-002-iam-serviceaccountsactas+cloudscheduler-jobsupdate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-cloudscheduler-002-iam-serviceaccountsactas+cloudscheduler-jobsupdate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-cloudscheduler-002-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudscheduler-002-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **Cloud Scheduler job running as a privileged service account**: The victim job's `httpTarget.oauthToken.serviceAccountEmail` points to `pl-prod-cs002-target`, which holds `roles/owner`. This is a latent risk before any attacker acts: anyone who can update the job can make it call any `googleapis.com` endpoint as that identity.
- **Service account holds `iam.serviceAccounts.actAs` on a service account with privileged project roles**: `pl-prod-cs002-start` holds actAs on `pl-prod-cs002-target` through an SA-scoped binding, which project-level IAM policy reviews miss.
- **Privilege escalation path via job update**: A principal with `cloudscheduler.jobs.update` (plus `cloudscheduler.jobs.get`) and actAs on the service account an existing job already runs as can escalate to that service account's permissions without creating any new resource. Graph-aware analysis should connect the job's `oauthToken` identity to every principal that can update the job.
- **Custom roles granting the toxic pair**: The whole attack surface lives in small custom roles (`gcp_cloudscheduler_002_sa_actas_min`, `gcp_cloudscheduler_002_cs_update_req`). Detection keyed only on predefined roles such as `roles/cloudscheduler.admin` or `roles/iam.serviceAccountUser` reports this project as clean.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` and `cloudscheduler.jobs.update` on the same principal for jobs that run as a privileged service account**: Treat the pairing like AWS `iam:PassRole` + a compute update permission, as a single toxic combination.
- **Apply least privilege to scheduler identities**: Give the service account in a job's `oauthToken` only the narrow role the job needs, never `roles/owner` or `roles/editor`, so hijacking the job is not equivalent to admin access.
- **Restrict actAs grants**: Prefer SA-scoped actAs bindings over project-wide `roles/iam.serviceAccountUser`, scope them with IAM Conditions, and remove grants on privileged service accounts that principals do not need.
- **Limit who can update scheduler jobs**: Keep `cloudscheduler.jobs.update` with the team that owns the jobs; an existing job is as dangerous as a new one because its privileged identity is already bound.
- **Review changes to scheduler job targets**: A job whose `httpTarget.uri` changes from a read-only endpoint to a mutating one such as `:setIamPolicy` deserves immediate review.
- **Audit with Policy Analyzer / IAM Recommender**: Regularly review which principals can update Cloud Scheduler jobs and which service accounts they can act as.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `cloudscheduler.googleapis.com/UpdateJob` -- an existing Cloud Scheduler job was modified; critical when `protoPayload.request.updateMask` touches `httpTarget` and the new URI points at a mutating endpoint such as `cloudresourcemanager.googleapis.com/v1/projects/{project_id}:setIamPolicy` while `oauthToken.serviceAccountEmail` is a privileged service account. This variant leaves an `UpdateJob` footprint rather than the `CreateJob` of gcp-cloudscheduler-001, and adds no new job to the job list
- `cloudscheduler.googleapis.com/RunJob` -- a job was force-triggered outside its schedule; highly suspicious when it immediately follows an `UpdateJob` by the same caller, especially for a job that normally fires once a year
- `cloudscheduler.googleapis.com/GetJob` -- job configuration read shortly before an `UpdateJob` by the same caller; part of the hijack chain (a Data Access audit log entry, recorded only when Data Access logs are enabled for Cloud Scheduler)
- `cloudscheduler.googleapis.com/ListJobs` -- job enumeration by a service account with no scheduling duties; reconnaissance for jobs running as privileged identities (Data Access audit log)
- `cloudresourcemanager.googleapis.com/SetIamPolicy` -- the project IAM policy was changed; flag when the request comes from a Cloud Scheduler job (authenticated as the job's `oauthToken` service account using a token minted by the Cloud Scheduler service agent) and adds a `roles/owner` or other privileged binding, especially for the identity that just updated the job
- `secretmanager.googleapis.com/AccessSecretVersion` -- a Secret Manager secret version was accessed; investigate when the caller is a service account that was granted `roles/owner` moments earlier

**Update-Run-Mutate Chain Pattern**:
- An `UpdateJob` that rewrites a job's `httpTarget` while keeping a privileged `oauthToken` service account, followed by `RunJob` from the same caller, then a `SetIamPolicy` that grants that caller a privileged role, is a strong signal of privilege escalation via Cloud Scheduler job hijack.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-cloudscheduler-002](https://pathfinding.cloud/paths/gcp/gcp-cloudscheduler-002) -- catalog entry for this privilege escalation path
- [Cloud Scheduler documentation: Use authentication with HTTP targets](https://cloud.google.com/scheduler/docs/http-target-auth) -- how `oauthToken` makes a job call Google APIs as a service account
- [GCP documentation: Service account actAs](https://cloud.google.com/iam/docs/service-accounts-actas) -- the `iam.serviceAccounts.actAs` permission that gates attaching a service account to a resource
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) -- Account Manipulation: Additional Cloud Credentials
