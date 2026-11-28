# gcp-cloudscheduler-001: Cloud Scheduler Job Create with actAs to Admin

**Category**: Privilege Escalation — Single Account, One-Hop, To Admin  
**Technique**: `iam.serviceAccounts.actAs` + `cloudscheduler.jobs.create` (new-actas)  
**Difficulty**: Medium  
**Points**: 10

---

## Overview

A service account with `iam.serviceAccounts.actAs` on a privileged service account and `cloudscheduler.jobs.create` can create a Cloud Scheduler HTTP job that specifies the privileged SA via `httpTarget.oauthToken.serviceAccountEmail`. When the job fires, the Cloud Scheduler service agent mints an OAuth token for the target SA and sends the HTTP request authenticated as that SA.

**Key difference from Cloud Build / Cloud Run attacks**: Cloud Scheduler's `oauthToken` mechanism does NOT expose the minted token to the attacker. The token is used only for the outbound HTTP call, and Cloud Scheduler restricts job target URIs to `googleapis.com` domains — no arbitrary attacker-controlled endpoints.

The attack's value is therefore not token theft, but IAM mutation: the job calls `projects.setIamPolicy` AS the privileged target SA, granting the starting SA `roles/owner`. The starting SA then reads the CTF flag using its own (newly elevated) credentials.

---

## Attack Path

```
starting_sa
  (iam.serviceAccounts.actAs on target_sa — SA-scoped, via minimal custom role)
  (cloudscheduler.jobs.create on project — via minimal custom role)
      ↓
  Creates Cloud Scheduler job:
    - URI: https://cloudresourcemanager.googleapis.com/v1/projects/PROJECT_ID:setIamPolicy
    - oauthToken: serviceAccountEmail = target_sa (requires actAs, enforced at job creation)
    - body: setIamPolicy JSON adding starting_sa to roles/owner
      ↓
  Cloud Scheduler service agent mints token for target_sa (project-wide, automatic)
  Job fires → setIamPolicy called as target_sa → starting_sa added to roles/owner
      ↓
  IAM propagates (~30s)
      ↓
starting_sa (now roles/owner via IAM mutation)
      ↓
  CTF flag read using starting_sa's own credentials
```

### Mermaid Diagram

```mermaid
graph LR
    A[starting_sa<br/>actAs on target_sa<br/>cloudscheduler.jobs.create] -->|create job oauthToken=target_sa| B[Cloud Scheduler Job<br/>URI: setIamPolicy<br/>body: add starting_sa to owner]
    B -->|service agent mints token for target_sa| C[target_sa<br/>roles/owner]
    C -->|job fires: setIamPolicy adds starting_sa to roles/owner| D[IAM Mutation<br/>starting_sa has roles/owner]
    D -->|starting_sa uses own credentials| E[CTF Flag<br/>Secret Manager]
```

---

## Infrastructure Deployed

| Resource | Purpose |
|----------|---------|
| `pl-prod-cs001-start@...` | Starting service account (no project role) |
| `pl-prod-cs001-target@...` | Target service account (`roles/owner`) |
| `gcp-cloudscheduler-001-sa-actas-min` | Custom role: `iam.serviceAccounts.actAs` only, bound on `target_sa` |
| `gcp-cloudscheduler-001-cs-create-req` | Custom role: `cloudscheduler.jobs.create`, bound at project level |
| `gcp-cloudscheduler-001-cs-create-help` | Custom role: `cloudscheduler.jobs.{get,list,run}` + recon perms, bound at project level |
| `pl-gcp-cloudscheduler-001-flag` | Secret Manager secret holding the CTF flag |

---

## Minimum Required Permissions

| Permission | Scope | Purpose |
|-----------|-------|---------|
| `iam.serviceAccounts.actAs` | On `target_sa` (SA-scoped) | Authorizes specifying `target_sa` in `httpTarget.oauthToken.serviceAccountEmail` — checked at job creation |
| `cloudscheduler.jobs.create` | Project | Create the malicious Cloud Scheduler job |

### Helpful Permissions (not required by the core technique)

| Permission | Purpose |
|-----------|---------|
| `cloudscheduler.jobs.get` | Verify the job was created correctly |
| `cloudscheduler.jobs.list` | Enumerate existing jobs (recon) |
| `cloudscheduler.jobs.run` | Force-trigger the job immediately without waiting for the schedule |
| `resourcemanager.projects.getIamPolicy` | Read the current IAM policy before constructing setIamPolicy body |
| `resourcemanager.projects.get` | Required by `gcloud scheduler jobs create` (gcloud-mechanic overhead) |
| `iam.serviceAccounts.list` | Enumerate SAs in the project to find actAs targets |
| `iam.serviceAccounts.getIamPolicy` | Inspect SA IAM policies to identify accounts the starting SA can actAs |

---

## Running the Demo

```bash
# Deploy the scenario
plabs apply

# Run the full attack demonstration
./demo_attack.sh

# Or run with the raw Cloud Scheduler REST API
./demo_attack.sh --api-only

# Clean up demo artifacts (attack job, IAM binding, .demo_active)
./cleanup_attack.sh
```

The demo script:
1. Retrieves all configuration from Terraform outputs — no manual credential setup required
2. Confirms `starting_sa` cannot read the flag (no project role)
3. Builds the `setIamPolicy` request body by reading the current IAM policy with deployer ADC
4. Creates a Cloud Scheduler job targeting `setIamPolicy`, with `oauthToken` = `target_sa`
5. Force-triggers the job immediately
6. Polls until `starting_sa` appears in `roles/owner`
7. Reads the CTF flag using `starting_sa`'s own (newly elevated) credentials

---

## CSPM Detection Guidance

### What CSPM tools should flag

1. **Service account holds `iam.serviceAccounts.actAs` on a service account with privileged project roles** — same as Cloud Build / Cloud Run; detection requires inspecting SA IAM policies (SA-scoped binding, not visible in `gcloud projects get-iam-policy`).

2. **Cloud Scheduler API enabled in a project where service accounts hold actAs on privileged identities** — enabling Cloud Scheduler is a force multiplier for actAs grants.

3. **Privilege escalation path: starting_sa → (actAs + cloudscheduler.jobs.create) → roles/owner** — graph-aware analysis connecting the actAs grant, Cloud Scheduler permission, and the target SA's project bindings.

### Detecting Abuse

```
# Cloud Scheduler job creation with custom oauth SA
protoPayload.methodName="google.cloud.scheduler.v1.CloudScheduler.CreateJob"
protoPayload.request.job.httpTarget.oauthToken.serviceAccountEmail:*

# setIamPolicy call from Cloud Scheduler service agent
protoPayload.methodName="SetIamPolicy"
protoPayload.authenticationInfo.principalEmail="service-PROJECT_NUMBER@gcp-sa-cloudscheduler.iam.gserviceaccount.com"

# Project IAM policy change adding a new owner
protoPayload.methodName="SetIamPolicy"
protoPayload.request.policy.bindings.role="roles/owner"
```

**Alert triggers to build**:
- `CreateJob` where `httpTarget.oauthToken.serviceAccountEmail` differs from the calling principal
- `SetIamPolicy` calls originating from the Cloud Scheduler service agent
- Any new `roles/owner` binding added to the project IAM policy

---

## MITRE ATT&CK

| Field | Value |
|-------|-------|
| Tactic | TA0004 — Privilege Escalation |
| Technique | T1098.001 — Account Manipulation: Additional Cloud Credentials |
| Technique | T1078.004 — Valid Accounts: Cloud Accounts |

---

## References

- [pathfinding.cloud — gcp-cloudscheduler-001](https://pathfinding.cloud/labs/gcp-cloudscheduler-001) — lab details and hints
- [Cloud Scheduler — HTTP targets with authentication](https://cloud.google.com/scheduler/docs/http-target-auth)
- [Cloud Scheduler service account requirements](https://cloud.google.com/scheduler/docs/configuring/cron-job-schedules) — oauthToken restricts URIs to googleapis.com
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas)
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/) — Additional Cloud Credentials
