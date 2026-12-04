# Cloud Build Build with actAs to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** new-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Submit a Cloud Build build pinned to a privileged target service account via `iam.serviceAccounts.actAs` + `cloudbuild.builds.create`, have the build step retrieve the target's OAuth token from the metadata server and print it to the build logs, then read it back from Cloud Logging to inherit the target's `roles/owner` project permissions
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate`
* **Schema Version:** 4.9.6
* **Pathfinding.cloud ID:** gcp-cloudbuild-001
* **MITRE Tactics:** TA0004 - Privilege Escalation, TA0006 - Credential Access
* **MITRE Techniques:** T1550.001 - Use Alternate Authentication Material: Application Access Token, T1078.004 - Valid Accounts: Cloud Accounts
* **CTF Flag Location:** secret-manager

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cb001-start` service account to the `pl-prod-cb001-target` service account by submitting a Cloud Build build that runs as the target and exfiltrating the target's OAuth access token through the build's Cloud Logging output.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cb001-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cb001-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-cb001-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cb001-target@{project_id}.iam.gserviceaccount.com` -- Cloud Build enforces actAs at build submission time when a custom service account is specified via `options.serviceAccount` (the GCP analog of `iam:PassRole`; `actas_required`)
- `cloudbuild.builds.create` on `//cloudbuild.googleapis.com/projects/{project_id}` -- submit a new Cloud Build build, the core of the technique; sufficient for the raw API path

**Helpful** (`pl-prod-cb001-start`):
- `cloudbuild.builds.get` -- poll build status to know when the build step finishes executing and the token is available in Cloud Logging; not needed when exfil is out-of-band via an attacker-controlled HTTP endpoint
- `logging.logEntries.list` -- read the target service account's OAuth token from Cloud Logging after the build step prints it to stdout (the demo's chosen exfil readback channel); not needed when exfil is out-of-band
- `resourcemanager.projects.get` -- required by `gcloud builds submit` only (gcloud-mechanic overhead); not needed with the raw Cloud Build v1 REST API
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
plabs enable gcp-cloudbuild-001-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudbuild-001-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cb001-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own. Your ADC identity is granted `roles/iam.serviceAccountTokenCreator` on it so the demo can impersonate it without a static key |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cb001-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project |
| Custom role `gcp_cloudbuild_001_sa_actas_min` bound to `pl-prod-cb001-start` on `pl-prod-cb001-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone. Never `roles/iam.serviceAccountUser` |
| Custom role `gcp_cloudbuild_001_cb_build_req` bound to `pl-prod-cb001-start` at the project level | The compute half of the vulnerability: `cloudbuild.builds.create` to submit a build pinned to the target, plus `cloudbuild.builds.get` to poll its status. Never `roles/cloudbuild.builds.editor` |
| Custom role `gcp_cloudbuild_001_cb_build_help` bound to `pl-prod-cb001-start` at the project level | The helpful permissions: log-exfil readback (`logging.logEntries.list`), the gcloud mechanic (`resourcemanager.projects.get`), and recon (`iam.serviceAccounts.list`, `iam.serviceAccounts.getIamPolicy`) |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cb001-target` | The privilege that makes running a build as the target service account valuable |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-cloudbuild-001-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

The scenario also enables the `cloudbuild.googleapis.com`, `secretmanager.googleapis.com` and `logging.googleapis.com` APIs on the project.

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes: the default `gcloud` mode (`gcloud builds submit --no-source`) and `--api-only` (the raw Cloud Build v1 REST API via `curl`, using only the technique minimum of `cloudbuild.builds.create` + `actAs`, plus the helpful `cloudbuild.builds.get` and `logging.logEntries.list` for polling and readback).

The script will:
1. Retrieve all configuration from Terraform outputs and impersonate the starting service account (no manual credential setup or static key required)
2. Confirm the starting service account's identity (via tokeninfo) and that it has no project-level privilege of its own (it cannot read the CTF flag)
3. Submit a Cloud Build build with `options.serviceAccount` set to the target service account and `options.logging: CLOUD_LOGGING_ONLY`, tagged `pl-cb001-{resource_suffix}`
4. Poll until the build completes
5. Read the target's exfiltrated OAuth token back from the build's Cloud Logging output
6. Verify the raw stolen token belongs to the target service account (tokeninfo), using it directly against Google REST APIs rather than gcloud re-impersonation
7. Prove `roles/owner` by writing a `pl-privesc-verified` project label with the stolen token, then restoring the original project labels
8. Read the CTF flag from Secret Manager with the raw stolen token and display it

**Gotcha: `CLOUD_LOGGING_ONLY` is required.** When a Cloud Build submission specifies a custom service account, the request must also set `options.logging: CLOUD_LOGGING_ONLY` (or specify a `logsBucket`); otherwise the API rejects the submission with an error about the default Cloud Storage logging bucket. This applies equally to the gcloud CLI and the raw REST API. In gcloud mode, `gcloud builds submit` may print a `PERMISSION_DENIED` warning related to logging setup at the end, but the build step still executes and the token is still exfiltrated.

#### Resources Created by Attack Script

- A Cloud Build build running as the target service account, tagged `pl-cb001-{resource_suffix}` (Cloud Build builds are immutable and cannot be deleted; it remains in the project's build history)
- Cloud Logging entries from the build step containing the target's exfiltrated OAuth token (short-lived)
- A temporary local build config file (removed automatically at exit)
- A `pl-privesc-verified` project label as proof of owner access (restored by the demo; removed by `cleanup_attack.sh` if still present)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-cloudbuild-001-iam-serviceaccountsactas+cloudbuild-buildscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-cloudbuild-001-iam-serviceaccountsactas+cloudbuild-buildscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to this scenario in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-cloudbuild-001-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudbuild-001-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **A service account holds `iam.serviceAccounts.actAs` on a service account with privileged project roles**: `pl-prod-cb001-start` can act as `pl-prod-cb001-target`, which holds `roles/owner`. The actAs grant is SA-scoped here (not project-level), so detection requires inspecting service account IAM policies, not just the project IAM policy.
- **The same principal also holds `cloudbuild.builds.create` on the project**: actAs on a privileged identity combined with the ability to submit builds is a complete privilege escalation path (`pl-prod-cb001-start` -> Cloud Build build -> `roles/owner`). Graph-aware analysis should connect the actAs grant, the Cloud Build permission, and the target's project bindings.
- **Cloud Build API enabled in a project where service accounts hold actAs on privileged identities**: enabling Cloud Build turns any such actAs grant into an easily exercised escalation.
- **Privileged permissions delivered through custom roles**: the entire attack surface lives in small custom roles (`gcp_cloudbuild_001_sa_actas_min`, `gcp_cloudbuild_001_cb_build_req`). Detection keyed only on predefined roles such as `roles/iam.serviceAccountUser` or `roles/cloudbuild.builds.editor` will miss it.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` on a privileged service account and `cloudbuild.builds.create` on the same principal**: treat this pairing like AWS `iam:PassRole` + `lambda:CreateFunction`, as a single toxic combination.
- **Apply least privilege to build service accounts**: replace `roles/owner` on any identity usable as a Cloud Build service account with narrowly scoped roles, so running a build as it is not equivalent to project ownership.
- **Restrict actAs grants with IAM Conditions**: scope `actAs`/`serviceAccountUser` bindings with conditions and prefer SA-scoped bindings over project-wide ones.
- **Constrain which service accounts builds may use**: review and limit the service accounts that Cloud Build users can attach via `options.serviceAccount`.
- **Audit custom roles, not just predefined roles**: include custom role permissions in IAM reviews and CSPM policy analysis.
- **Enable Policy Analyzer / IAM Recommender audits**: regularly review which principals can submit builds and which service accounts they can act as, removing unused or overly broad `actAs` grants.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `cloudbuild.googleapis.com/CreateBuild` -- a Cloud Build build was submitted (logged as `google.devtools.cloudbuild.v1.CloudBuild.CreateBuild`); inspect `protoPayload.request.build.serviceAccount` and alert when it names a service account different from the submitter, especially a privileged one. A custom service account paired with `options.logging = CLOUD_LOGGING_ONLY` is the configuration this exfil channel relies on
- `cloudbuild.googleapis.com/GetBuild` -- build status polling that immediately follows a `CreateBuild` by the same caller; a corroborating signal of the submit-then-wait exfiltration chain
- `logging.googleapis.com/ListLogEntries` -- log entries read via `gcloud logging read` or the raw `entries:list` API; investigate when the reader is a service account with no logging duties, immediately after it submitted a build
- `secretmanager.googleapis.com/AccessSecretVersion` -- a Secret Manager secret version was accessed; investigate when the caller identity is the build's service account shortly after a `CreateBuild` event
- `cloudresourcemanager.googleapis.com/UpdateProject` -- project metadata written; a common owner-level verification step in real intrusions

**Submit-Exfiltrate Chain Pattern**:
- A `CreateBuild` event whose `serviceAccount` differs from the caller's own identity, followed by `GetBuild` polling, then `ListLogEntries` calls by the same caller, then API calls authenticated as the build's service account, is a strong signal of PassRole-style privilege escalation via Cloud Build. Complement audit-log analysis with inspection of the build logs themselves (`resource.type="build"`): build step output containing OAuth access tokens (`access_token`, `ya29.`-prefixed strings) or markers such as `EXFIL_TOKEN` indicates token exfiltration.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-cloudbuild-001](https://pathfinding.cloud/paths/gcp/gcp-cloudbuild-001) -- catalog entry for this privilege escalation path
- [Cloud Build: Configure user-specified service accounts](https://cloud.google.com/build/docs/securing-builds/configure-user-specified-service-accounts) -- `options.serviceAccount` and the `options.logging` requirement
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) -- the GCP analog of `iam:PassRole`
- [NetSPI gcpwn](https://github.com/NetSPI/gcpwn) -- the CREATE_CLOUDBUILD_BUILD_AS_SA module this technique mirrors
- [MITRE ATT&CK T1550.001](https://attack.mitre.org/techniques/T1550/001/) -- Use Alternate Authentication Material: Application Access Token
