# Cloud Run Image Update with actAs to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** existing-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Hijack an existing Cloud Run service bound to a privileged target service account by swapping its container image via `iam.serviceAccounts.actAs` + `run.services.update`, using a public Docker Hub image (no Artifact Registry access needed), execute arbitrary code as the target, and exfiltrate its OAuth token from the metadata server through the service's logs to inherit its `roles/owner` project permissions
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate`
* **Schema Version:** 4.9.4
* **Pathfinding.cloud ID:** gcp-cloudrunserviceimages-002
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation, TA0006 - Credential Access
* **MITRE Techniques:** T1550.001 - Use Alternate Authentication Material: Application Access Token, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cri002-start` service account to the `pl-prod-cri002-target` service account by updating an existing Cloud Run service that already runs as the target, swapping its image for one running attacker code, and exfiltrating the target's OAuth access token from the metadata server through the service's logs.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cri002-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cri002-target@{project_id}.iam.gserviceaccount.com`

### Starting Permissions

**Required** (`pl-prod-cri002-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cri002-target@{project_id}.iam.gserviceaccount.com` -- Cloud Run re-checks actAs on the service's CURRENT runtime service account for ANY update, including an image-only change that does not touch the SA field (`actas_required` -- the GCP analog of `iam:PassRole`)
- `run.services.update` on `//run.googleapis.com/projects/{project_id}/locations/{region}/services/{victim_service_name}` -- replaces the victim service's container image with an attacker-controlled one, the core of the technique

**Helpful** (`pl-prod-cri002-start`):
- `run.operations.get` on `//run.googleapis.com/projects/{project_id}/locations/{region}/operations/-` -- polls the async long-running operation that `services.update` returns; convenient for confirming the new revision rolled out but not required -- the startup-thread exfiltration fires at deploy time regardless of whether the LRO is polled
- `run.services.get` on `//run.googleapis.com/projects/{project_id}/locations/-/services/-` -- demo-payload mechanic: `gcloud run services update` reads the service before patching and the demo fetches the service URL. Not part of the core technique; an attacker whose payload exfiltrates via container egress does not need it
- `logging.logEntries.list` on `//logging.googleapis.com/projects/{project_id}` -- demo-payload mechanic: this demo reads the target service account's OAuth token back from the Cloud Run logs the swapped-in container printed to (gcpwn `--exfil-mode logs`). Not part of the core technique
- `run.routes.invoke` -- invoke the updated service to trigger a fresh per-request exfiltration (gcpwn `--invoke`); without it the invoke returns 403, but the new revision's startup instance already exfiltrates the token, so the attack itself succeeds
- `run.services.list` -- enumerate existing Cloud Run services to find one running as a privileged service account to hijack
- `iam.serviceAccounts.list` -- enumerate other service accounts in the project to identify actAs targets
- `iam.serviceAccounts.getIamPolicy` -- inspect IAM policy bindings on candidate service accounts to find actAs grants

*Verified NOT needed at all:* `run.services.create` (this path updates an existing service, it does not create one), `resourcemanager.projects.get`, `run.services.setIamPolicy`, `run.services.getIamPolicy`. `artifactregistry.repositories.downloadArtifacts` is not needed: a public Docker Hub image is pulled server-side by Cloud Run's service agent. Note that `run.services.invoke` is not a valid GCP IAM permission -- the permission Cloud Run checks on invocation is `run.routes.invoke`.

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
plabs enable gcp-cloudrunserviceimages-002-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudrunserviceimages-002-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cri002-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cri002-target@{project_id}.iam.gserviceaccount.com` | Privileged target service account holding `roles/owner` on the project |
| Victim Cloud Run service `pl-cri002-victim-{resource_suffix}` running as `pl-prod-cri002-target` | The pre-existing service the attacker hijacks. Deployed from the benign public `us-docker.pkg.dev/cloudrun/container/hello` image; the attack swaps this image |
| Custom role `gcp_cloudrunserviceimages_002_sa_actas_min` bound to `pl-prod-cri002-start` on `pl-prod-cri002-target` only (SA-scoped) | The PassRole-equivalent half of the vulnerability: `iam.serviceAccounts.actAs` on the target service account alone, which Cloud Run re-checks for any update of a service running as it. Never `roles/iam.serviceAccountUser` |
| Custom role `gcp_cloudrunserviceimages_002_cr_update_req` bound to `pl-prod-cri002-start` at the project level | The compute half of the vulnerability: the required set (`run.services.update`, `run.operations.get`) that lets the starting account replace the victim's image and poll its async update operation. The demo-payload mechanics live in the `cr_update_help` role. Never `roles/run.admin` |
| Custom role `gcp_cloudrunserviceimages_002_cr_update_help` bound to `pl-prod-cri002-start` at the project level | The helpful permissions: current-config read (`run.services.get`), log-exfil readback (`logging.logEntries.list`), the invoke trigger (`run.routes.invoke`), and recon (`run.services.list`, `iam.serviceAccounts.list`, `iam.serviceAccounts.getIamPolicy`) |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cri002-target` | The privilege that makes running code as the target service account valuable |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-gcp-cloudrunserviceimages-002-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script supports two modes, both verified green: the default `gcloud` mode and `--api-only` (raw Cloud Run v2 REST via `curl`).

The script will:
1. Confirm the starting service account's identity (via tokeninfo) and that it has no project-level privilege of its own (it cannot read the CTF flag)
2. Update the pre-existing victim Cloud Run service, swapping its image for the PUBLIC Docker Hub image `docker.io/library/python:3.13-slim` with an inline command override that boots a Python payload from the `EXFIL_PAYLOAD` environment variable. The payload fetches the target's OAuth token and email from the local metadata server and prints them (flushed) to Cloud Run logs. `iam.serviceAccounts.actAs` on the target is re-checked on this update even though the service account field is unchanged, which is the crux of the technique; no Artifact Registry access is involved anywhere
3. In `--api-only` mode, drive the raw Cloud Run v2 REST API instead: `services.patch` with `updateMask=template`, then poll the async LRO via `run.operations.get`
4. Optionally invoke the updated service with an OIDC identity token minted as the starting service account (the new revision's startup instance already exfiltrates during the health check, so this is a best-effort fresh trigger)
5. Read the exfiltrated token from the Cloud Run logs (`logging.logEntries.list` -- the same `--exfil-mode logs` channel gcpwn uses)
6. Verify the raw stolen token belongs to the target service account (tokeninfo), using the raw bearer token directly against Google REST APIs, never gcloud re-impersonation
7. Read the CTF flag from Secret Manager with the raw stolen token and display it

A note on payload mechanics: `gcloud`'s `--args` list splits values on commas, so the comma-heavy Python payload travels in the `EXFIL_PAYLOAD` environment variable -- via `--env-vars-file` (YAML/JSON, no comma parsing) in gcloud mode and as a plain env entry in the raw JSON body in `--api-only` mode. Every `print` carries `flush=True` because container stdout is block-buffered when piped to the logging agent.

#### Resources Created by Attack Script

- A new revision of the existing victim service `pl-cri002-victim-{resource_suffix}`, running as the target service account from the public Docker Hub image `docker.io/library/python:3.13-slim` with the inline exfil command (restored to the benign hello image by `cleanup_attack.sh`; also restored best-effort by the demo's exit trap on abnormal exit)
- A temporary env-vars file carrying the `EXFIL_PAYLOAD` (removed automatically at exit)
- Local shell variables holding the exfiltrated OAuth access token for the duration of the demo (no persistent credential material)
- A `.demo_active` marker file

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-cloudrunserviceimages-002-iam-serviceaccountsactas+run-servicesupdate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudrunserviceimages-002-to-admin` in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-cloudrunserviceimages-002-iam-serviceaccountsactas+run-servicesupdate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudrunserviceimages-002-to-admin` in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-cloudrunserviceimages-002-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudrunserviceimages-002-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **`run.services.update` + `iam.serviceAccounts.actAs` delivered through CUSTOM roles rather than `roles/run.admin` or `roles/iam.serviceAccountUser`**: Any principal that can update a Cloud Run service *and* holds actAs on that service's runtime identity can replace the service's image and run arbitrary code as that identity. A CSPM that only models predefined roles will miss the pairing when it hides inside custom roles scoped to exactly `run.services.update` + `actAs`.
- **Existing services running as service accounts that hold elevated project roles**: Flag any Cloud Run service whose runtime service account holds `roles/editor`, `roles/owner`, or another broad primitive role -- it is a standing hijack target for anyone who can update it. The finding is the combination of the privileged runtime identity and an updater who holds actAs on it.
- **Cloud Run `UpdateService` events that change a service's container image**: An update that swaps the image -- especially to an external public image or one with a command/args override -- by a principal that does not normally operate the service is a strong indicator of hijack. Track image provenance and caller history per service.
- **Services updated from public Docker Hub images instead of Artifact Registry**: The attack needs zero registry permissions because Cloud Run's service agent pulls `docker.io/...` images server-side. Registry-centric controls scoped to AR do not constrain this path.
- **Cloud Logging-based detection of metadata token access from Cloud Run containers**: Containers that reach `http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/` and print tokens/emails to stdout are exfiltration payloads. Alert on Cloud Run revision stdout containing long `ya29.`/OAuth token strings.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` and `run.services.update` on the same principal for a service that runs as a privileged target service account**: Treat this pairing the same way you would treat AWS `iam:PassRole` + `lambda:UpdateFunctionCode` -- as a single toxic combination.
- **Apply least privilege to runtime service accounts**: Replace `roles/owner` on Cloud Run runtime identities with narrowly scoped roles, so hijacking a service's image is not equivalent to near-admin access.
- **Restrict actAs grants with IAM Conditions**: Scope `actAs`/`serviceAccountUser` bindings with conditions and prefer SA-scoped bindings over project-wide ones.
- **Model custom roles in your CSPM/graph tooling, not just predefined roles**: This scenario's entire attack surface lives in two small custom roles (one SA-scoped `actAs` role, one `update`+`operations.get` project-level role). Detection logic keyed on `roles/run.admin` membership will produce a false "clean" result here.
- **Audit `UpdateService` events for image and runtime-identity changes**: A Cloud Run service whose image is replaced with an external public image, by a caller who does not otherwise hold the runtime account's permissions, deserves review.
- **Enable Policy Analyzer / IAM Recommender audits**: Regularly review which principals can update Cloud Run services and which service accounts they can act as, removing unused or overly broad `actAs` grants.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `run.googleapis.com/UpdateService` -- an existing Cloud Run service was updated; inspect the request for a changed `template.containers[].image` (especially an external public image) and flag updates by callers who do not otherwise hold the runtime service account's permissions
- `run.googleapis.com/GetOperation` -- long-running-operation polling that immediately follows an `UpdateService`; a corroborating signal of the update-then-wait exfiltration chain
- `run.googleapis.com/GetService` -- service metadata retrieval shortly before/after an `UpdateService` by the same caller; part of the hijack chain
- `logging.googleapis.com/ListLogEntries` -- log entries read via `gcloud logging read` or the raw `entries:list` API; investigate when the reader is a service account with no logging duties, immediately after it updated a Cloud Run service -- this is the exfiltration channel
- `secretmanager.googleapis.com/AccessSecretVersion` -- a Secret Manager secret version was accessed; investigate when the caller identity is the target service account shortly after an `UpdateService` event
- `cloudresourcemanager.googleapis.com/UpdateProject` -- project metadata written; a common owner-level verification step in real intrusions

**Update-Hijack-Exfiltrate Chain Pattern**:
- An `UpdateService` event that swaps the container image on a service whose runtime `serviceAccount` differs from the caller's own identity, followed by LRO polling, then `ListLogEntries` calls by the same caller, then API calls authenticated as the runtime service account, is a strong signal of PassRole-style privilege escalation via Cloud Run image hijack. Complement audit-log analysis with Cloud Logging inspection for the payload itself: Cloud Run revision stdout containing OAuth access tokens (`ya29.`-prefixed) or metadata-server fetch patterns (`urlopen` to `metadata.google.internal`).

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-cloudrunserviceimages-002](https://pathfinding.cloud/paths/gcp/gcp-cloudrunserviceimages-002) -- catalog entry for this privilege escalation path
- [NetSPI gcpwn](https://github.com/NetSPI/gcpwn) -- the UPDATE_CLOUDRUN_SERVICE_IMAGE_AS_SA privilege escalation edge (status VALIDATED, actAs always required on the current runtime SA) in gcpwn's defined edges, modeled on the minimum of `run.services.update` + `actAs`
- [Cloud Run documentation: Service identity](https://cloud.google.com/run/docs/securing/service-identity) -- official documentation on the runtime service account attached to a Cloud Run service
- [GCP metadata server documentation](https://cloud.google.com/compute/docs/metadata/default-metadata-values) -- how workloads retrieve their attached service account's OAuth access token
- [MITRE ATT&CK T1550.001](https://attack.mitre.org/techniques/T1550/001/) -- Use Alternate Authentication Material: Application Access Token
