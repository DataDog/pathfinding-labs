# Gen1 Cloud Function Code Update to Existing Admin SA

* **Category:** Privilege Escalation
* **Sub-Category:** existing-actas
* **Path Type:** one-hop
* **Target:** to-admin
* **Points:** 10
* **Environments:** prod
* **Cost Estimate:** $0/mo
* **Cost Estimate When Demo Executed:** $0/mo
* **Technique:** Replace the source code of an existing 1st-generation Cloud Function that already runs as a privileged service account, then invoke it through the `CallFunction` API and exfiltrate the function's OAuth access token from the local metadata server to inherit its `roles/owner` project permissions. No new function (and no `cloudfunctions.functions.create`) is needed — only `cloudfunctions.functions.update`.
* **Terraform Variable:** `enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate`
* **Schema Version:** 4.9.2
* **Pathfinding.cloud ID:** gcp-cloudfunctionsv1-002
* **CTF Flag Location:** secret-manager
* **MITRE Tactics:** TA0004 - Privilege Escalation, TA0006 - Credential Access
* **MITRE Techniques:** T1550.001 - Use Alternate Authentication Material: Application Access Token, T1078.004 - Valid Accounts: Cloud Accounts, T1525 - Implant Internal Image

## Objective

Your objective is to learn how to exploit a privilege escalation vulnerability that allows you to move from the `pl-prod-cfv1002-start` service account to the `pl-prod-cfv1002-target` service account by **replacing the code** of an existing 1st-generation Cloud Function that already runs as the target, invoking it via the `CallFunction` API, and exfiltrating its OAuth access token from the function's metadata server.

- **Start:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1002-start@{project_id}.iam.gserviceaccount.com`
- **Destination resource:** `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1002-target@{project_id}.iam.gserviceaccount.com`

> **Create vs. update, gen1 vs. gen2.** This is the 1st-generation *update* variant. Unlike `gcp-cloudfunctionsv1-001` (which *creates* a new function), here a privileged function already exists — Terraform pre-deploys `pl-cfv1002-victim-<suffix>` **running as the privileged `pl-prod-cfv1002-target` and building as a separate minimal `pl-prod-cfv1002-build`** — and you only hold `cloudfunctions.functions.update`. As with all gen1 paths: invocation is through the `CallFunction` API (`cloudfunctions.functions.call`), not Cloud Run, so there is no `run.routes.invoke`; the function's return value comes back in the `:call` response `.result`. A gen1 code update triggers a rebuild, and the API re-checks `iam.serviceAccounts.actAs` on the function's existing runtime **and** build service account — which are two different accounts here, so you need `actAs` on **both**.

### Starting Permissions

**Required** (`pl-prod-cfv1002-start`):
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1002-target@{project_id}.iam.gserviceaccount.com` -- the privileged **runtime** identity (`serviceAccountEmail`) the victim runs as; a gen1 code update re-checks `actAs` on the existing runtime SA even for a code-only change
- `iam.serviceAccounts.actAs` on `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1002-build@{project_id}.iam.gserviceaccount.com` -- the separate minimal **build** identity (`buildServiceAccount`); the rebuild re-checks `actAs` on the build SA too
- `cloudfunctions.functions.update` on `//cloudfunctions.googleapis.com/projects/{project_id}/locations/-/functions/{function_name}` -- replaces the existing function's source code and configuration in place
- `cloudfunctions.functions.call` on `//cloudfunctions.googleapis.com/projects/{project_id}/locations/-/functions/{function_name}` -- invokes the function through the `CallFunction` API; the function executes as the target service account and its returned body (the stolen token) comes back in `.result`

**Helpful** (`pl-prod-cfv1002-start`):
- `cloudfunctions.functions.sourceCodeSet` on `//cloudfunctions.googleapis.com/projects/{project_id}/locations/-/functions/{function_name}` -- obtains a signed upload URL (`generateUploadUrl`) and stages the replacement source (the handler that reads the metadata server). Not strictly required: an attacker can instead host the replacement source archive in their own GCS bucket and pass it as the function source, skipping `generateUploadUrl` entirely.
- `cloudfunctions.operations.get` -- polls the gen1 update long-running operation to know when the function is ACTIVE. Not strictly required: a gen1 function is invoked by name, so you can instead sleep and retry the `CallFunction` invoke. Also called internally by `gcloud functions deploy`.
- `cloudfunctions.functions.get` -- required by `gcloud functions deploy` only (GetFunction preflight to read current config); not needed with the raw PATCH API
- `resourcemanager.projects.get` -- required by `gcloud functions deploy` only (project metadata preflight); not needed with the raw API
- `iam.serviceAccounts.list` -- enumerate service accounts to identify which privileged SA is attached to the victim function
- `iam.serviceAccounts.getIamPolicy` -- inspect IAM policy bindings on candidate service accounts to confirm the attached SA is high-value
- `cloudfunctions.functions.list` -- list existing gen1 functions to find the privileged victim function and the SA it runs as

## Self-hosted Lab Setup

### Prerequisites

1. Install the `plabs` CLI:
   ```bash
   brew install pathfinding-labs/tap/plabs
   ```
2. Configure your GCP project and credentials in `~/.plabs/plabs.yaml` (or run `plabs init` if you haven't already)
3. Make sure your `gcloud` CLI login and Application Default Credentials are the SAME identity: `gcloud auth login --update-adc`

### Deploy with plabs non-interactive

```bash
plabs enable gcp-cloudfunctionsv1-002-to-admin
plabs apply
```

### Deploy with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudfunctionsv1-002-to-admin` in the scenarios list
3. Press `space` to enable it
4. Press `a` to apply

## Attack

### Scenario Specific Resources Created

| Resource Identifier | Purpose |
| -- | -- |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1002-start@{project_id}.iam.gserviceaccount.com` | Starting service account with no project-level roles of its own |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1002-target@{project_id}.iam.gserviceaccount.com` | Privileged target (runtime) service account holding `roles/owner`; the victim runs as it and its token is stolen |
| `//iam.googleapis.com/projects/{project_id}/serviceAccounts/pl-prod-cfv1002-build@{project_id}.iam.gserviceaccount.com` | Separate, non-privileged Cloud Build build service account (`roles/cloudbuild.builds.builder` + `roles/storage.objectViewer` + `roles/artifactregistry.writer` + `roles/logging.logWriter`); the victim builds as it |
| `pl-cfv1002-victim-{suffix}` (gen1 Cloud Function) | Pre-deployed "existing production" function running as the target SA and building as the minimal build SA, with benign hello-world code the attacker replaces |
| `pl-cfv1002-src-{project_id}-{suffix}` (GCS bucket) | Staging bucket holding the benign hello-world source archive for the initial deploy |
| IAM custom role granting `iam.serviceAccounts.actAs`, bound to `pl-prod-cfv1002-start` on **both** `pl-prod-cfv1002-target` and `pl-prod-cfv1002-build` | The vulnerable grants that let the starting account re-attach the runtime and build identities on a code update (gen1 re-checks both) |
| IAM custom role granting `cloudfunctions.functions.update` / `.call` at the project level, bound to `pl-prod-cfv1002-start` | The update + invoke permissions (raw-API required set) that combine with `actAs` to complete the escalation (`sourceCodeSet` and `operations.get` sit in the helpful role — `sourceCodeSet` only gates `generateUploadUrl`, which the attacker can skip by hosting source in their own GCS bucket, and `operations.get` only polls the update) |
| IAM custom role (`gcp_cloudfunctionsv1_002_helpful`) bound to `pl-prod-cfv1002-start` | The helpful permissions: `cloudfunctions.functions.sourceCodeSet` (gates `generateUploadUrl` — substitutable by hosting source in an attacker-owned GCS bucket), gcloud mechanics plus recon to find the victim function and the SA it runs as |
| IAM binding: `roles/owner` on the project granted to `pl-prod-cfv1002-target` | The privilege that makes running code as the target service account valuable |
| `//secretmanager.googleapis.com/projects/{project_id}/secrets/pl-cfv1002-flag/versions/latest` | CTF flag stored as a Secret Manager secret version |

### Solution

For a narrative, step-by-step walkthrough of this attack (CTF writeup style), see:

[Solution](solution.md)

### Automated Demo

#### Executing the automated demo_attack script

The script will:
1. Display a step-by-step walkthrough with color-coded output
2. Confirm the starting SA has no project-level access of its own
3. Write an inline gen1 Cloud Function handler that queries the local metadata server for its own identity's OAuth access token
4. **Update the existing victim function in place** (`gcloud functions deploy --no-gen2` on a function that already exists = `UpdateFunction`), replacing its code while keeping the target service account attached as runtime and build identity
5. Invoke the hijacked function through the `CallFunction` API (`cloudfunctions.functions.call`); the token comes back in the `.result` field
6. Capture the target service account's OAuth access token
7. Verify successful privilege escalation using the exfiltrated token against a `roles/owner`-gated API
8. Read the CTF flag from Secret Manager using the exfiltrated access token and display it

Run `./demo_attack.sh --api-only` to perform the same attack with the raw Cloud Functions v1 REST API (generateUploadUrl + PATCH + operations poll + `:call`), which needs only the true minimum permissions.

#### Resources Modified by Attack Script

- The existing victim gen1 Cloud Function's source code is replaced in place (its service account is unchanged)
- A replacement source archive is uploaded to a Cloud Functions-managed presigned GCS URL
- Local shell variables hold the exfiltrated OAuth access token for the duration of the demo (no persistent credential material)

`cleanup_attack.sh` restores the victim function to its original hello-world code.

#### With plabs non-interactive

```bash
plabs demo --list
plabs demo gcp-cloudfunctionsv1-002-cloudfunctions-functionsupdate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudfunctionsv1-002-to-admin` in the scenarios list
3. Press `r` to run the demo script

### Cleanup

#### With plabs non-interactive

```bash
plabs cleanup --list
plabs cleanup gcp-cloudfunctionsv1-002-cloudfunctions-functionsupdate
```

#### With plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudfunctionsv1-002-to-admin` in the scenarios list
3. Press `c` to run the cleanup script

## Teardown

### Teardown with plabs non-interactive

```bash
plabs disable gcp-cloudfunctionsv1-002-to-admin
plabs apply
```

### Teardown with plabs tui

1. Launch the TUI: `plabs`
2. Navigate to `gcp-cloudfunctionsv1-002-to-admin` in the scenarios list
3. Press `space` to disable it
4. Press `D` to destroy

## Defend

### Detecting Misconfiguration (CSPM)

#### What CSPM tools should detect

- **Principals who can `update` a Cloud Function that runs as a more-privileged service account**: Code-update rights on an existing privileged function are as dangerous as create rights — the attacker inherits an already-attached privileged identity without ever passing a service account themselves. Flag `cloudfunctions.functions.update` held by a principal who is not otherwise equal in privilege to the function's runtime service account.
- **The gen1 `buildServiceAccount` field as a second `actAs` sink**: A gen1 code update rebuilds the source, re-checking `actAs` on both the runtime and the build service account. A tool that models only the runtime identity will under-count the attack surface.
- **Service accounts that are valid `actAs` targets for a less-privileged principal AND hold a broad project role**: Flag any service account reachable via `actAs` that also holds `roles/owner`, `roles/editor`, or another broad primitive role, especially when an existing function already runs as it.
- **Cloud Functions gen1 as a distinct attack surface from gen2 / Cloud Run**: Gen1 invocation goes through `cloudfunctions.functions.call`, a different permission on a different API than gen2's `run.routes.invoke`. Model both generations.
- **`roles/owner`/`roles/editor` service accounts missing scoped-down alternatives**: Broad primitive roles make any compute that runs as the identity a high-value target.

#### Prevention Recommendations

- **Treat `cloudfunctions.functions.update` on a privileged function as equivalent to `create` + `actAs`**: Restrict who can update functions that run as privileged service accounts, not just who can create them.
- **Apply least privilege to the function's runtime and build service accounts**: Replace `roles/owner` with narrowly scoped roles so that hijacking the function's code does not yield near-admin access.
- **Scope `actAs`/`serviceAccountUser` bindings with IAM Conditions**: Time-bound or resource-bound these grants rather than granting unconditional standing access.
- **Audit `cloudfunctions.functions.call` grants alongside `update` and `actAs` grants**: A principal that can update a privileged function and call it needs no further permissions to exfiltrate the attached identity's token.
- **Enable Organization Policy constraints and Policy Analyzer / IAM Recommender audits**: Review which principals can update Cloud Functions and which service accounts those functions run as.

### Detecting Abuse (CloudSIEM)

#### Cloud Audit Log Events to Monitor

- `cloudfunctions.googleapis.com/UpdateFunction` -- an existing function's source code was replaced; flag updates where the caller does not otherwise hold the attached service account's permissions
- `cloudfunctions.googleapis.com/CallFunction` -- the function was invoked directly via the API; correlate with a recent `UpdateFunction` event for the same function to catch an update-then-invoke exfiltration pattern. For gen1 this is the primary invocation signal (no Cloud Run `run.routes.invoke`)
- `cloudbuild.googleapis.com/...` build events -- the rebuild that runs as the `buildServiceAccount`; a build whose service account differs from the submitting identity is corroborating signal
- `secretmanager.googleapis.com/AccessSecretVersion` -- investigate when the caller is the target service account shortly after an `UpdateFunction`/`CallFunction` pair

**Update-Invoke-Exfiltrate Chain Pattern**:
- An `UpdateFunction` event on a function whose attached service account is more privileged than the caller, followed within minutes by a `CallFunction` event for that same function, followed by API calls authenticated as the attached service account, is a strong signal of privilege escalation via in-place function code replacement.

#### Detonation logs

_Detonation log integration (Stratus Red Team / Grimoire) is planned for a future release._

## References

- [pathfinding.cloud/paths/gcp/gcp-cloudfunctionsv1-002](https://pathfinding.cloud/paths/gcp/gcp-cloudfunctionsv1-002) -- catalog entry for this privilege escalation path
- [GCP Cloud Functions documentation: Service identity](https://cloud.google.com/functions/docs/securing/function-identity) -- the runtime service account attached to a Cloud Function
- [GCP Cloud Functions: Build service account](https://cloud.google.com/functions/docs/securing/function-identity#build_identity) -- the Cloud Build identity used at deploy/update time
- [GCP metadata server documentation](https://cloud.google.com/compute/docs/metadata/default-metadata-values) -- how workloads retrieve their attached service account's OAuth access token
- [MITRE ATT&CK T1550.001](https://attack.mitre.org/techniques/T1550/001/) -- Use Alternate Authentication Material: Application Access Token
