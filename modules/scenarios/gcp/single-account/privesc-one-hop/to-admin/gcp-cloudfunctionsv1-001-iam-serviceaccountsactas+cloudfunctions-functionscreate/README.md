# Gen1 Cloud Function Creation with actAs to Admin

* **Category:** Privilege Escalation
* **Sub-Category:** new-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Deploy a 1st-generation Cloud Function configured to run as a privileged service account via `iam.serviceAccounts.actAs`, invoke it through the `CallFunction` API, and exfiltrate the function's OAuth access token from the local metadata server to inherit its `roles/owner` project permissions. A gen1 deploy re-checks `actAs` on both the runtime and the Cloud Build build service account, so the attacker holds `actAs` on two accounts: the privileged target (runtime) and a separate minimal build SA.
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate`
* **Schema Version:** 4.9.2
* **Pathfinding.cloud ID:** gcp-cloudfunctionsv1-001
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation, TA0006 - Credential Access
* **MITRE Techniques:** T1550.001 - Use Alternate Authentication Material: Application Access Token, T1078.004 - Valid Accounts: Cloud Accounts

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cfv1001-start` service account to the `pl-prod-cfv1001-target` service account by deploying a **1st-generation** Cloud Function configured to run as the target, invoking it via the `CallFunction` API, and exfiltrating its OAuth access token from the function's metadata server.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1001-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1001-target@{project_id}.iam.gserviceaccount.com`

> **Gen1 vs. gen2.** This is the 1st-generation variant of `gcp-cloudrunservicefunctions-001`. The two differences that matter: (1) a gen1 function is invoked through the Cloud Functions `CallFunction` API (`cloudfunctions.functions.call`), not through Cloud Run — there is no `run.routes.invoke` and no OIDC identity token; the function's return value comes straight back in the `:call` response `.result` field. (2) A gen1 deploy builds the source with Cloud Build, and the API re-checks `iam.serviceAccounts.actAs` on **both** the runtime service account (`serviceAccountEmail`) and the build service account (`buildServiceAccount`). This lab models that realistically with **two separate accounts**: `pl-prod-cfv1001-target` is the privileged runtime identity (`roles/owner`, whose token is stolen), and `pl-prod-cfv1001-build` is a separate, non-privileged account holding only the minimal Cloud Build permissions. The attacker therefore needs `actAs` on **both** — two distinct grants. (If `buildServiceAccount` is omitted, the build falls back to the Compute Engine default service account and the attacker needs `actAs` on that instead.)

### Starting Permissions

**Required** (`pl-prod-cfv1001-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1001-target@{project_id}.iam.gserviceaccount.com` -- allows attaching the **privileged target** service account as the function's runtime identity (`serviceAccountEmail`); this is the account whose OAuth token is stolen
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1001-build@{project_id}.iam.gserviceaccount.com` -- allows attaching the **separate, minimal build** service account as the function's Cloud Build build identity (`buildServiceAccount`); a gen1 deploy re-checks `actAs` on the build account as well as the runtime account
- `cloudfunctions.functions.create` on `//cloudfunctions.googleapis.com/projects/{project_id}/locations/-` -- allows deploying a new gen1 Cloud Function anywhere in the project
- `cloudfunctions.functions.call` on `//cloudfunctions.googleapis.com/projects/{project_id}/locations/-/functions/-` -- invokes the function through the `CallFunction` API. The function executes as the target service account regardless of who calls it, and its returned body (the stolen token) comes back in the response `.result` field. This is the gen1 analog of gen2's `run.routes.invoke` — note it is a *different permission on a different API*.

**Helpful** (`pl-prod-cfv1001-start`):
- `cloudfunctions.functions.sourceCodeSet` on `//cloudfunctions.googleapis.com/projects/{project_id}/locations/-` -- obtains a signed upload URL (`generateUploadUrl`) to stage the function's source archive (the handler that reads the metadata server). Not strictly required: an attacker can instead host the source archive in their own GCS bucket and pass it as the function source, skipping `generateUploadUrl` entirely.
- `cloudfunctions.operations.get` -- polls the gen1 deploy long-running operation to know when the function is ACTIVE. Not strictly required: a gen1 function is invoked by name, so you can instead sleep and retry the `CallFunction` invoke until it succeeds. Also called internally by `gcloud functions deploy`.
- `cloudfunctions.functions.get` -- required by `gcloud functions deploy` only: `gcloud` checks whether the function already exists (create vs. update path) before submitting; not needed with the raw API
- `resourcemanager.projects.get` -- required by `gcloud functions deploy` only: `gcloud` calls a project metadata preflight before submitting the deploy; not needed with the raw API
- `iam.serviceAccounts.list` -- enumerate other service accounts in the project to identify impersonation targets
- `iam.serviceAccounts.getIamPolicy` -- inspect IAM policy bindings on candidate service accounts to find `actAs` grants (predefined `roles/iam.serviceAccountUser` or a custom role granting `iam.serviceAccounts.actAs`)

## Self-hosted Lab Setup

### Prerequisites

1. Install the `plabs` CLI:
   ```bash
   brew install pathfinding-labs/tap/plabs
   ```
2. Configure your GCP project and credentials in `~/.plabs/plabs.yaml` (or run `plabs init` if you haven't already)
3. Make sure your `gcloud` CLI login and Application Default Credentials are the SAME identity: `gcloud auth login --update-adc` (Terraform reads ADC to determine your identity and grants it impersonation rights; the demo script uses the `gcloud` CLI session, so a mismatch causes `--impersonate-service-account` calls to fail)

### Deploy with plabs non-interactive

```bash
plabs enable gcp-cloudfunctionsv1-001-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudfunctionsv1-001-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1001-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1001-target@{project_id}.iam.gserviceaccount.com` | Privileged target (runtime) service account holding `roles/owner`; the function runs as it and its OAuth token is stolen |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1001-build@{project_id}.iam.gserviceaccount.com` | Separate, non-privileged Cloud Build build service account holding only `roles/cloudbuild.builds.builder` + `roles/storage.objectViewer` + `roles/artifactregistry.writer` + `roles/logging.logWriter`; passed as `buildServiceAccount` |
| IAM custom role granting `iam.serviceAccounts.actAs`, bound to `pl-prod-cfv1001-start` on **both** `pl-prod-cfv1001-target` and `pl-prod-cfv1001-build` | The vulnerable PassRole-equivalent grants: `actAs` on the runtime SA (to attach it) and `actAs` on the build SA (gen1 re-checks the build identity) |
| IAM custom role granting `cloudfunctions.functions.create` / `.call` at the project level, bound to `pl-prod-cfv1001-start` | The deploy + invoke permissions (raw-API required set) that combine with `actAs` to complete the escalation (`sourceCodeSet` and `operations.get` sit in the helpful role — `sourceCodeSet` only gates `generateUploadUrl`, which the attacker can skip by hosting source in their own GCS bucket, and `operations.get` only polls the deploy) |
| IAM custom role (`gcp_cloudfunctionsv1_001_helpful`) bound to `pl-prod-cfv1001-start` at the project level | The helpful permissions: `cloudfunctions.functions.sourceCodeSet` (gates `generateUploadUrl` — substitutable by hosting source in an attacker-owned GCS bucket), gcloud mechanics (`cloudfunctions.functions.get`, `resourcemanager.projects.get` — needed only by `gcloud functions deploy`, not the raw API) plus recon (`iam.serviceAccounts.list`, `iam.serviceAccounts.getIamPolicy`) so the starting SA can find the actAs target itself |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cfv1001-target` | The privilege that makes running code as the target service account valuable, and that supplies the Cloud Build permissions the build needs |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-cfv1001-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script will:
1. Display a step-by-step walkthrough with color-coded output
2. Show the `gcloud` commands being executed and their results
3. Write an inline gen1 Cloud Function handler that queries the local metadata server for its own identity's OAuth access token and returns it in the HTTP response body
4. Deploy a brand-new 1st-generation Cloud Function (`gcloud functions deploy --no-gen2`) with `--service-account` set to the privileged target SA (runtime) and `--build-service-account` set to the separate minimal build SA — exercising `actAs` on both accounts
5. Invoke the function through the `CallFunction` API (`cloudfunctions.functions.call`); the function's returned body is handed back directly in the `:call` response `.result` field — no OIDC token, no `setIamPolicy`, no Cloud Run invoke permission
6. Capture the target service account's OAuth access token from the `.result` payload
7. Verify successful privilege escalation by using the exfiltrated token to call a `roles/owner`-gated API the starting account cannot reach on its own
8. Read the CTF flag from Secret Manager using the exfiltrated access token and display it

Run `./demo_attack.sh --api-only` to perform the same attack with the raw Cloud Functions v1 REST API, which needs only the true minimum permissions (no `cloudfunctions.functions.get` / `resourcemanager.projects.get` gcloud mechanics).

#### Resources Created by Attack Script

- A new 1st-generation Cloud Function configured to build and run as the target service account
- A Cloud Build build (run as the minimal build service account via `buildServiceAccount`) that compiles the source into the deployed artifact
- A source archive uploaded to a Cloud Functions-managed presigned GCS URL (no storage IAM on the attacker identity — the signed URL handles the upload)
- Local shell variables holding the exfiltrated OAuth access token for the duration of the demo (no persistent credential material)

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-cloudfunctionsv1-001-iam-serviceaccountsactas+cloudfunctions-functionscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudfunctionsv1-001-to-admin` in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-cloudfunctionsv1-001-iam-serviceaccountsactas+cloudfunctions-functionscreate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudfunctionsv1-001-to-admin` in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-cloudfunctionsv1-001-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudfunctionsv1-001-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **Service accounts holding `iam.serviceAccounts.actAs` combined with `cloudfunctions.functions.create`**: Any principal that can both attach a service account to new compute *and* create that compute is functionally able to steal the attached service account's OAuth token. Neither permission alone is dangerous -- it is the pairing that matters, exactly like AWS `iam:PassRole` + `lambda:CreateFunction`.
- **The gen1 `buildServiceAccount` field as a second `actAs` sink**: A gen1 deploy attaches a service account *twice* — as the runtime identity and as the Cloud Build build identity. A tool that models only the runtime `serviceAccount` field will miss that the build identity is an equally privileged attachment point. When both point at the same privileged account, a single `actAs` grant is enough; when they differ, either attachment is independently exploitable.
- **Service accounts that are valid `actAs` targets for a less-privileged principal AND hold a broad project role**: Flag any service account reachable via `actAs` (through `roles/iam.serviceAccountUser` *or* a custom role scoped to just `actAs`) that also holds `roles/owner`, `roles/editor`, or another broad primitive role. This toxic combination is the actual finding -- not either permission in isolation.
- **Cloud Functions gen1 as a distinct attack surface from gen2 / Cloud Run**: Gen1 invocation goes through `cloudfunctions.functions.call`, a different permission on a different API than gen2's `run.routes.invoke`. A CSPM rule written only around gen2 (Cloud Run) invocation will not flag a principal who can `call` a gen1 function that runs as a privileged identity. Model both generations.
- **`roles/owner`/`roles/editor` service accounts missing scoped-down alternatives**: Broad primitive roles grant administrative access across most GCP services (`roles/owner` includes Secret Manager payload access and IAM administration), making any compute that can assume that identity a high-value target.

#### Prevention Recommendations

- **Never co-locate `iam.serviceAccounts.actAs` and `cloudfunctions.functions.create` (or any compute-create permission) on the same principal for a privileged target service account**: Treat this pairing the same way you would treat AWS `iam:PassRole` + `lambda:CreateFunction` -- as a single toxic combination, not two independent low-risk grants.
- **Scope the Cloud Build build service account explicitly and minimally**: Do not let a privileged `roles/owner` account serve as a build identity. Restrict which accounts may be passed as `buildServiceAccount`, and apply least privilege to the Compute Engine default service account (the gen1 build default) so that reusing it does not hand the build broad project access.
- **Apply least privilege to the target service account**: Replace `roles/owner` with narrowly scoped predefined or custom roles that grant only the permissions the workload actually needs, so that impersonating or attaching the account is not automatically equivalent to near-admin access.
- **Restrict who can attach service accounts to new compute with IAM Conditions**: Scope `actAs`/`serviceAccountUser` bindings with conditions (time-bound access, resource-tag bound) rather than granting unconditional standing access.
- **Audit `cloudfunctions.functions.call` grants alongside `actAs` grants**: A principal that can both deploy a gen1 function as a privileged identity and `call` it needs no further permissions to exfiltrate the attached identity's token — there is no public-exposure or `setIamPolicy` step to catch.
- **Enable Organization Policy constraints and Policy Analyzer / IAM Recommender audits**: Regularly review which principals can create Cloud Functions and which service accounts they can attach (runtime and build), removing unused or overly broad `actAs` grants.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `cloudfunctions.googleapis.com/CreateFunction` -- a new gen1 Cloud Function was deployed; inspect the `serviceAccountEmail` and `buildServiceAccount` fields in the request to see which identities it runs and builds as, and flag deployments where the caller's own identity does not otherwise hold those service accounts' permissions
- `cloudfunctions.googleapis.com/UpdateFunction` -- an existing function's source code or attached service account was changed; the same detection logic applies
- `cloudfunctions.googleapis.com/CallFunction` -- a function was invoked directly via the API; correlate with a recent `CreateFunction`/`UpdateFunction` event for the same function to catch a create-then-invoke exfiltration pattern. For gen1 this is the primary invocation signal (there is no corresponding Cloud Run `run.routes.invoke`)
- `cloudbuild.googleapis.com/...` build events -- the source build that runs as the `buildServiceAccount`; a build whose service account differs from the submitting identity is corroborating signal
- `secretmanager.googleapis.com/AccessSecretVersion` -- a Secret Manager secret version was accessed; investigate when the caller identity is the target service account shortly after a `CreateFunction`/`CallFunction` pair for an unrelated function

**Create-Invoke-Exfiltrate Chain Pattern**:
- A `CreateFunction` event where the attached runtime/build service account differs from the caller's own identity, followed within minutes by a `CallFunction` event for that same function, followed by API calls authenticated as the attached service account, is a strong signal of PassRole-style privilege escalation via Cloud Functions.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-cloudfunctionsv1-001](https://pathfinding.cloud/paths/gcp/gcp-cloudfunctionsv1-001) -- catalog entry for this privilege escalation path
- [GCP Cloud Functions documentation: Service identity](https://cloud.google.com/functions/docs/securing/function-identity) -- official documentation on the runtime service account attached to a Cloud Function
- [GCP Cloud Functions: Build service account](https://cloud.google.com/functions/docs/securing/function-identity#build_identity) -- the Cloud Build identity used at deploy time and how to set it
- [GCP metadata server documentation](https://cloud.google.com/compute/docs/metadata/default-metadata-values) -- how workloads retrieve their attached service account's OAuth access token
- [MITRE ATT&CK T1550.001](https://attack.mitre.org/techniques/T1550/001/) -- Use Alternate Authentication Material: Application Access Token
