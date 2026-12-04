# gcp-cloudbuild-001: Cloud Build Build with actAs to Admin

**Category**: Privilege Escalation — Single Account, One-Hop, To Admin  
**Technique**: `iam.serviceAccounts.actAs` + `cloudbuild.builds.create` (new-actas)  
**Difficulty**: Medium  
**Points**: 10

---

## Overview

A service account with `iam.serviceAccounts.actAs` on a privileged service account and `cloudbuild.builds.create` can submit a Cloud Build build that pins the privileged service account as the build's service account (`options.serviceAccount`). Build steps execute inside a worker whose GCE metadata server exposes the target service account's short-lived OAuth token to any process running in the build.

This is the GCP analog of the AWS `iam:PassRole` + `lambda:CreateFunction` technique: `actAs` is the GCP permission checked at resource creation time when you want to run a compute resource *as* a different identity, and `cloudbuild.builds.create` is what initiates that resource.

One important gotcha: when specifying a custom `serviceAccount` in a Cloud Build submission, the request **must** also set `options.logging: CLOUD_LOGGING_ONLY` (or specify a `logsBucket`). If neither is set the API rejects the submission with a clear error. This is a Cloud Build API requirement that applies equally to the gcloud CLI and the raw REST API.

---

## Attack Path

```
starting_sa
  (iam.serviceAccounts.actAs on target_sa — SA-scoped, via minimal custom role)
  (cloudbuild.builds.create on project — via minimal custom role)
      ↓
  Cloud Build build submitted with options.serviceAccount = target_sa
  options.logging: CLOUD_LOGGING_ONLY
      ↓
  Build step executes as target_sa
  Fetches OAuth token from GCE metadata server → prints to stdout
  Token lands in Cloud Logging
      ↓
  Attacker reads token from Cloud Logging (logging.logEntries.list)
      ↓
target_sa (roles/owner on project)
      ↓
  CTF flag read via Secret Manager REST API using raw bearer token
```

### Mermaid Diagram

```mermaid
graph LR
    A[starting_sa<br/>actAs on target_sa<br/>cloudbuild.builds.create] -->|submit build pinned to target_sa| B[Cloud Build Build<br/>runs as target_sa<br/>options.logging=CLOUD_LOGGING_ONLY]
    B -->|metadata server token fetch| C[target_sa<br/>roles/owner]
    B -->|token exfil via stdout| D[Cloud Logging<br/>EXFIL_TOKEN entry]
    D -->|attacker reads token| C
    C -->|raw bearer token| E[CTF Flag<br/>Secret Manager]
```

---

## Infrastructure Deployed

| Resource | Purpose |
|----------|---------|
| `pl-prod-cb001-start@...` | Starting service account (no project role) |
| `pl-prod-cb001-target@...` | Target service account (`roles/owner`) |
| `gcp-cloudbuild-001-sa-actas-min` | Custom role: `iam.serviceAccounts.actAs` only, bound on `target_sa` |
| `gcp-cloudbuild-001-cb-build-req` | Custom role: `cloudbuild.builds.create` + `cloudbuild.builds.get`, bound at project level |
| `gcp-cloudbuild-001-cb-build-help` | Custom role: `logging.logEntries.list` + gcloud-mechanic permissions, bound at project level |
| `pl-gcp-cloudbuild-001-flag` | Secret Manager secret holding the CTF flag |

---

## Minimum Required Permissions

| Permission | Scope | Purpose |
|-----------|-------|---------|
| `iam.serviceAccounts.actAs` | On `target_sa` (SA-scoped) | GCP analog of `iam:PassRole` — authorizes binding `target_sa`'s identity to the build |
| `cloudbuild.builds.create` | Project | Submit the Cloud Build build |

### Helpful Permissions (not required by the core technique)

| Permission | Purpose |
|-----------|---------|
| `cloudbuild.builds.get` | Poll build status; also needed to list builds |
| `logging.logEntries.list` | Read the exfiltrated token from Cloud Logging after the build finishes |
| `resourcemanager.projects.get` | Required by `gcloud builds submit` only — not needed with the raw Cloud Build v1 API |
| `iam.serviceAccounts.list` | Enumerate SAs in the project to find actAs targets |
| `iam.serviceAccounts.getIamPolicy` | Inspect SA IAM policies to identify accounts the starting SA can actAs |

---

## Running the Demo

```bash
# Deploy the scenario
plabs apply   # (or: terraform apply)

# Run the full attack demonstration
./demo_attack.sh

# Or run with the raw Cloud Build REST API (technique minimum only)
./demo_attack.sh --api-only

# Clean up demo artifacts (project label, .demo_active)
./cleanup_attack.sh
```

The demo script:
1. Retrieves all configuration from Terraform outputs — no manual credential setup required
2. Confirms `starting_sa` cannot read the flag (no project role)
3. Submits a Cloud Build build pinned to `target_sa`
4. Polls until the build completes
5. Reads the exfiltrated OAuth token from Cloud Logging
6. Verifies the token belongs to `target_sa` via the Google tokeninfo API
7. Proves `roles/owner` by writing a project label (round-trips to restore it)
8. Reads the CTF flag using the exfiltrated token against the Secret Manager REST API directly

---

## CSPM Detection Guidance

### What CSPM tools should flag

A well-configured CSPM or IaC scanner should detect at least one of:

1. **Service account holds `iam.serviceAccounts.actAs` on a service account with privileged project roles** — the core misconfiguration enabling this attack. The actAs grant is SA-scoped here (not project-level), so detection requires inspecting SA IAM policies, not just project IAM policies.

2. **Cloud Build API enabled in a project where service accounts hold actAs on privileged identities** — enabling Cloud Build in a project is a force multiplier for any `actAs` grant that would otherwise be difficult to exercise.

3. **Privilege escalation path: starting_sa → (actAs + cloudbuild.builds.create) → roles/owner** — graph-aware analysis connecting the actAs grant, the Cloud Build permission, and the target SA's project bindings.

### Detecting Abuse

Cloud Logging captures the full audit trail:

```
# Cloud Build submission with custom service account
protoPayload.methodName="google.devtools.cloudbuild.v1.CloudBuild.CreateBuild"
protoPayload.request.build.serviceAccount="projects/.../serviceAccounts/..."

# Build step logs (stdout → Cloud Logging under CLOUD_LOGGING_ONLY)
resource.type="build"
textPayload:"EXFIL_TOKEN"
```

**Alert triggers to build**:
- `CreateBuild` where `request.build.serviceAccount` is a different SA than the submitter
- `CreateBuild` with `options.logging = CLOUD_LOGGING_ONLY` (the exfil-enabling flag)
- Cloud Build log entries containing metadata server token values (`EXFIL_TOKEN`, `access_token`)

---

## MITRE ATT&CK

| Field | Value |
|-------|-------|
| Tactic | TA0004 — Privilege Escalation, TA0006 — Credential Access |
| Technique | T1550.001 — Use Alternate Authentication Material: Application Access Token |
| Technique | T1078.004 — Valid Accounts: Cloud Accounts |

---

## References

- [pathfinding.cloud — gcp-cloudbuild-001](https://pathfinding.cloud/labs/gcp-cloudbuild-001) — lab details and hints
- [Cloud Build — Specifying a service account](https://cloud.google.com/build/docs/securing-builds/configure-user-specified-service-accounts) — `options.serviceAccount` and `options.logging` requirements
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas) — the GCP analog of `iam:PassRole`
- [gcpwn — CREATE_CLOUDBUILD_BUILD_AS_SA](https://github.com/NetSPI/gcpwn) — the gcpwn module this technique mirrors
- [MITRE ATT&CK T1550.001](https://attack.mitre.org/techniques/T1550/001/) — Application Access Token abuse
