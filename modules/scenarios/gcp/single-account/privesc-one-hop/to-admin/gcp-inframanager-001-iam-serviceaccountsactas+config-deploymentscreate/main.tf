terraform {
  required_providers {
    google = {
      source                = "hashicorp/google"
      configuration_aliases = [google.prod]
    }
    google-beta = {
      source                = "hashicorp/google-beta"
      configuration_aliases = [google-beta.prod]
    }
    time = {
      source = "hashicorp/time"
    }
  }
}

# Auto-detect the deployer's identity so we can grant them impersonation rights
# on the starting SA — no user-supplied email needed, no static key.
data "google_client_openid_userinfo" "deployer" {
  provider = google.prod
}

locals {
  # Full path_id — used everywhere except the SA account_id (30-char cap).
  path_id = "gcp-inframanager-001"
  # Shortened form used only in google_service_account.account_id.
  sa_id_prefix = "im001"
  env          = var.environment
  # Member string for whoever ran terraform apply (human user vs service account).
  # NOTE: must stay on ONE line — the HCL parser rejects a line-ending ternary in locals.
  deployer_member = endswith(data.google_client_openid_userinfo.deployer.email, ".iam.gserviceaccount.com") ? "serviceAccount:${data.google_client_openid_userinfo.deployer.email}" : "user:${data.google_client_openid_userinfo.deployer.email}"
}

# =============================================================================
# Required APIs (lab prerequisite — enable before dependent resources)
# =============================================================================
# disable_on_destroy=false everywhere: other workloads in the project may depend
# on these services, and IM/Cloud Build service agents should not be torn down.

resource "google_project_service" "config" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "config.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}

resource "google_project_service" "cloudbuild" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "cloudbuild.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}

resource "google_project_service" "storage" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "storage.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}

resource "google_project_service" "secretmanager" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "secretmanager.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}

resource "google_project_service" "logging" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "logging.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}

resource "google_project_service" "cloudresourcemanager" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "cloudresourcemanager.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}

# =============================================================================
# Service Accounts
# =============================================================================

# Starting SA — the attacker's initial identity. Holds only the attacker-side
# custom roles below (actAs on target_sa + config.deployments.create + recon).
resource "google_service_account" "starting_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${local.env}-${local.sa_id_prefix}-start"
  display_name = "Pathfinding Labs - ${local.env} - ${local.path_id} - Starting SA"
}

# Target SA — the privileged identity. The attacker's Infrastructure Manager
# deployment runs Terraform in a Cloud Build container authenticated as this SA.
resource "google_service_account" "target_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${local.env}-${local.sa_id_prefix}-target"
  display_name = "Pathfinding Labs - ${local.env} - ${local.path_id} - Target SA (privileged)"
}

# Target SA holds roles/owner — the prize. The on-container local-exec provisioner
# runs AS target_sa and calls projects.setIamPolicy to grant starting_sa
# roles/owner. roles/owner also natively includes secretmanager.versions.access,
# so no separate secretAccessor grant is needed to read the flag.
resource "google_project_iam_member" "target_sa_owner" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# =============================================================================
# ATTACKER-SIDE custom roles (mirror scenario.yaml permissions.required/helpful)
# =============================================================================

# Required (SA-scoped) — the minimal actAs permission, bound ON target_sa only.
# This is the GCP analog of iam:PassRole: it lets starting_sa name target_sa as
# the Infrastructure Manager deployment's --service-account. Never
# roles/iam.serviceAccountUser (which bundles more than actAs).
resource "google_project_iam_custom_role" "sa_actas_min" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_sa_actas_min"
  title       = "Pathfinding Labs - ${local.path_id} - Minimal SA ActAs"
  description = "Grants only iam.serviceAccounts.actAs — the single permission needed to name target_sa as an Infrastructure Manager deployment's service account. Bound on target_sa only, never at project level."
  permissions = ["iam.serviceAccounts.actAs"]
}

# Required (project-scoped) — the core technique permission.
resource "google_project_iam_custom_role" "req" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_req"
  title       = "Pathfinding Labs - ${local.path_id} - Required"
  description = "Core attack permission at project level: config.deployments.create to create an Infrastructure Manager deployment running attacker-staged Terraform as target_sa."
  permissions = [
    "config.deployments.create",
  ]
}

# Helpful — gcloud mechanics + recon. Mirrors scenario.yaml permissions.helpful
# 1:1. NOT part of the modeled vulnerability, but granted so the starting SA can
# recon the project and poll deployment status.
resource "google_project_iam_custom_role" "help" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_help"
  title       = "Pathfinding Labs - ${local.path_id} - Helpful (gcloud mechanics + recon)"
  description = "Helpful perms (scenario.yaml permissions.helpful): poll/enumerate deployments, read project IAM policy for the on-container setIamPolicy, gcloud-mechanic resourcemanager.projects.get, and SA recon. Not part of the modeled vulnerability."
  permissions = [
    "config.deployments.get",
    "config.deployments.list",
    "resourcemanager.projects.getIamPolicy",
    "resourcemanager.projects.get",
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
  ]
}

# THE VULNERABILITY (part 1, SA-scoped): starting_sa can actAs target_sa.
resource "google_service_account_iam_member" "starting_sa_actas_target" {
  provider           = google.prod
  service_account_id = google_service_account.target_sa.name
  role               = google_project_iam_custom_role.sa_actas_min.name
  member             = "serviceAccount:${google_service_account.starting_sa.email}"
}

# THE VULNERABILITY (part 2, project-scoped): starting_sa can create IM deployments.
resource "google_project_iam_member" "starting_sa_req" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.req.name
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# Helpful role at project level.
resource "google_project_iam_member" "starting_sa_help" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.help.name
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# Deployer gets serviceAccountTokenCreator on starting_sa (impersonation; no key).
resource "google_service_account_iam_member" "deployer_token_creator" {
  provider           = google.prod
  service_account_id = google_service_account.starting_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.deployer_member
}

# =============================================================================
# LAB PREREQUISITES (NOT attacker permissions — the environment the attack needs)
# =============================================================================

# Prereq 1: Infrastructure Manager service agent must hold actAs on target_sa.
# IM launches the Cloud Build worker via this Google-managed agent, which runs
# its own actAs check against the deployment's --service-account. We reuse the
# same minimal actAs custom role rather than roles/iam.serviceAccountUser.
#
# The gcp-sa-config service agent is NOT auto-created merely by enabling the
# Config API, and binding IAM to its not-yet-existent email fails at apply with
# "service account ... does not exist" (confirmed on a live apply). We force the
# agent's creation with google_project_service_identity (google-beta) and bind
# actAs to the email it returns, so the grant always targets a real principal.
resource "google_project_service_identity" "config" {
  provider = google-beta.prod
  project  = var.project_id
  service  = "config.googleapis.com"

  depends_on = [google_project_service.config]
}

# The agent returned by google_project_service_identity is eventually consistent:
# immediately after it is created, setIamPolicy on the target SA still reports the
# gcp-sa-config agent as non-existent (confirmed twice on live applies). Wait for
# it to propagate to the IAM member-validation path before binding actAs.
resource "time_sleep" "wait_for_config_identity" {
  depends_on      = [google_project_service_identity.config]
  create_duration = "90s"
}

resource "google_service_account_iam_member" "im_service_agent_actas" {
  provider           = google.prod
  service_account_id = google_service_account.target_sa.name
  role               = google_project_iam_custom_role.sa_actas_min.name
  member             = "serviceAccount:${google_project_service_identity.config.email}"

  depends_on = [time_sleep.wait_for_config_identity]
}

# Prereq 2: target_sa needs Infrastructure Manager state-backend permissions at
# project level. The IM state backend sidecar runs as target_sa; without
# config.deployments.getLock the revision fails at tf-plan with REVISION_FAILED.
resource "google_project_iam_custom_role" "tgt_state" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_tgt_state"
  title       = "Pathfinding Labs - ${local.path_id} - Target SA IM State"
  description = "Infrastructure Manager state-backend permissions the IM sidecar needs while running as target_sa: getState/updateState/getLock. Lab prerequisite, not an attacker permission."
  permissions = [
    "config.deployments.getState",
    "config.deployments.updateState",
    "config.deployments.getLock",
  ]
}

resource "google_project_iam_member" "target_sa_tgt_state" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.tgt_state.name
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# Prereq 3: GCS buckets for the Terraform source and artifacts (attacker-staged
# infra — single project, so google.prod is correct).
resource "google_storage_bucket" "source" {
  provider                    = google.prod
  project                     = var.project_id
  name                        = "pl-${local.sa_id_prefix}-src-${var.project_id}-${var.resource_suffix}"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  labels = {
    environment = local.env
    scenario    = local.path_id
    purpose     = "im-terraform-source"
  }

  depends_on = [google_project_service.storage]
}

resource "google_storage_bucket" "artifacts" {
  provider                    = google.prod
  project                     = var.project_id
  name                        = "pl-${local.sa_id_prefix}-art-${var.project_id}-${var.resource_suffix}"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  labels = {
    environment = local.env
    scenario    = local.path_id
    purpose     = "im-artifacts"
  }

  depends_on = [google_project_service.storage]
}

# target_sa needs roles/storage.admin (not objectAdmin) on the artifacts bucket:
# Infrastructure Manager pre-validates bucket access including storage.buckets.get,
# which objectAdmin does not grant.
resource "google_storage_bucket_iam_member" "target_sa_artifacts_admin" {
  provider = google.prod
  bucket   = google_storage_bucket.artifacts.name
  role     = "roles/storage.admin"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# =============================================================================
# CTF Flag Resource (to-admin pattern: Secret Manager secret)
# =============================================================================
# roles/owner (held by target_sa) includes secretmanager.versions.access. After
# the on-container setIamPolicy grants starting_sa roles/owner, starting_sa reads
# this flag with its own newly-elevated credentials — no extra grant needed.
resource "google_secret_manager_secret" "flag" {
  provider  = google.prod
  project   = var.project_id
  secret_id = "pl-${local.path_id}-flag"

  labels = {
    environment = local.env
    scenario    = local.path_id
    purpose     = "ctf-flag"
  }

  replication {
    auto {}
  }

  depends_on = [google_project_service.secretmanager]
}

resource "google_secret_manager_secret_version" "flag" {
  provider    = google.prod
  secret      = google_secret_manager_secret.flag.id
  secret_data = var.flag_value
}
