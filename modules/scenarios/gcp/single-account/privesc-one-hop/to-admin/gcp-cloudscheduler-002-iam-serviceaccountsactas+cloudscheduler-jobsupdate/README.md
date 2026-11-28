# gcp-cloudscheduler-002: Cloud Scheduler Job Update with actAs to Admin

**Category**: Privilege Escalation — Single Account, One-Hop, To Admin  
**Technique**: `iam.serviceAccounts.actAs` + `cloudscheduler.jobs.update` + `cloudscheduler.jobs.get` (existing-actas)  
**Difficulty**: Medium  
**Points**: 10

---

## Overview

A service account with `iam.serviceAccounts.actAs` on a privileged service account and `cloudscheduler.jobs.{get,update}` can read and modify an existing Cloud Scheduler job that already runs as the privileged SA via `httpTarget.oauthToken`. The attacker replaces the job's target URI and body to call `projects.setIamPolicy` AS the privileged SA, granting themselves `roles/owner`.

This is the **existing-actas** variant: unlike [gcp-cloudscheduler-001](../gcp-cloudscheduler-001-iam-serviceaccountsactas+cloudscheduler-jobscreate/), no new resource is created. The attacker exploits a pre-existing Cloud Scheduler job that already has the target SA's identity bound via `oauthToken`. They only need update permission to redirect the job's destination — the actAs relationship already exists in the environment.

---

## Attack Path

```
starting_sa
  (iam.serviceAccounts.actAs on target_sa — SA-scoped, via minimal custom role)
  (cloudscheduler.jobs.{get,update} on project — via minimal custom role)
      ↓
  Reads victim Cloud Scheduler job:
    - pl-cs002-victim-job-{suffix} (created by Terraform, runs as target_sa)
    - Current URI: cloudresourcemanager.googleapis.com/v1/projects/PROJECT_ID (benign GET)
      ↓
  Updates victim job:
    - New URI: cloudresourcemanager.googleapis.com/v1/projects/PROJECT_ID:setIamPolicy
    - New body: setIamPolicy JSON adding starting_sa to roles/owner
    - oauthToken SA unchanged (still target_sa)
      ↓
  Cloud Scheduler service agent mints token for target_sa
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
    A[starting_sa<br/>actAs on target_sa<br/>jobs.get + jobs.update] -->|read + update job| B[Victim Cloud Scheduler Job<br/>was: benign GET<br/>now: setIamPolicy body]
    B -->|service agent mints token for target_sa| C[target_sa<br/>roles/owner]
    C -->|job fires: setIamPolicy adds starting_sa to roles/owner| D[IAM Mutation<br/>starting_sa has roles/owner]
    D -->|starting_sa uses own credentials| E[CTF Flag<br/>Secret Manager]
```

---

## Infrastructure Deployed

| Resource | Purpose |
|----------|---------|
| `pl-prod-cs002-start@...` | Starting service account (no project role) |
| `pl-prod-cs002-target@...` | Target service account (`roles/owner`) |
| `pl-cs002-victim-job-{suffix}` | Pre-existing victim Cloud Scheduler job (runs as target_sa) |
| `gcp-cloudscheduler-002-sa-actas-min` | Custom role: `iam.serviceAccounts.actAs` only, bound on `target_sa` |
| `gcp-cloudscheduler-002-cs-update-req` | Custom role: `cloudscheduler.jobs.{get,update}`, bound at project level |
| `gcp-cloudscheduler-002-cs-update-help` | Custom role: `cloudscheduler.jobs.{list,run}` + recon perms, bound at project level |
| `pl-gcp-cloudscheduler-002-flag` | Secret Manager secret holding the CTF flag |

---

## Minimum Required Permissions

| Permission | Scope | Purpose |
|-----------|-------|---------|
| `iam.serviceAccounts.actAs` | On `target_sa` (SA-scoped) | Authorized at update time when oauthToken SA is confirmed |
| `cloudscheduler.jobs.get` | Project | Read the victim job before updating |
| `cloudscheduler.jobs.update` | Project | Redirect the job's target to `setIamPolicy` |

---

## Running the Demo

```bash
plabs apply

./demo_attack.sh
./demo_attack.sh --api-only

./cleanup_attack.sh
```

The demo script:
1. Retrieves all configuration from Terraform outputs
2. Confirms `starting_sa` cannot read the flag
3. Discovers the victim job and reads its current configuration
4. Builds the `setIamPolicy` body using deployer ADC to read the current IAM policy
5. Updates the victim job's `httpTarget` to call `setIamPolicy`
6. Force-triggers the job
7. Polls until `starting_sa` appears in `roles/owner`
8. Reads the CTF flag using `starting_sa`'s own (newly elevated) credentials

---

## CSPM Detection Guidance

### What CSPM tools should flag

1. **Service account holds `iam.serviceAccounts.actAs` on a SA with privileged project roles** — same detection as the create variant; the actAs grant is SA-scoped.

2. **Cloud Scheduler job `httpTarget.oauthToken.serviceAccountEmail` points to a SA with admin-level project roles** — this is the latent risk in the environment even before the attacker acts; the victim job is already dangerous to have.

3. **Privilege escalation path: starting_sa → (actAs + cloudscheduler.jobs.update on job with privileged SA)** — graph-aware analysis.

### Detecting Abuse

```
# Job update that changes the URI (potential job hijack)
protoPayload.methodName="google.cloud.scheduler.v1.CloudScheduler.UpdateJob"
protoPayload.request.updateMask:*httpTarget*

# setIamPolicy from Cloud Scheduler service agent (the IAM mutation)
protoPayload.methodName="SetIamPolicy"
protoPayload.authenticationInfo.principalEmail~"@gcp-sa-cloudscheduler.iam.gserviceaccount.com"
```

---

## MITRE ATT&CK

| Field | Value |
|-------|-------|
| Tactic | TA0004 — Privilege Escalation |
| Technique | T1098.001 — Account Manipulation: Additional Cloud Credentials |
| Technique | T1078.004 — Valid Accounts: Cloud Accounts |

---

## Comparison with gcp-cloudscheduler-001

| Aspect | gcp-cloudscheduler-001 (new-actas) | gcp-cloudscheduler-002 (existing-actas) |
|--------|------------------------------------|-----------------------------------------|
| Required permissions | `cloudscheduler.jobs.create` + `actAs` | `cloudscheduler.jobs.{get,update}` + `actAs` |
| Creates new resource? | Yes (new job) | No (updates existing job) |
| Stealth | More visible (new job in list) | Less visible (modifies existing job) |
| Attack pre-condition | None (can always create) | Victim job must already exist with privileged SA |
| Detection footprint | CreateJob audit log | UpdateJob audit log |

---

## References

- [pathfinding.cloud — gcp-cloudscheduler-002](https://pathfinding.cloud/labs/gcp-cloudscheduler-002) — lab details and hints
- [Cloud Scheduler — HTTP targets with authentication](https://cloud.google.com/scheduler/docs/http-target-auth)
- [GCP `iam.serviceAccounts.actAs`](https://cloud.google.com/iam/docs/service-accounts-actas)
- [MITRE ATT&CK T1098.001](https://attack.mitre.org/techniques/T1098/001/)
