terraform {
  required_providers {
    google = {
      source                = "hashicorp/google"
      configuration_aliases = [google.prod]
    }
  }
}

locals {
  path_id = "gcp-cloudbuild-001"
  # google_service_account.account_id is capped at 30 characters. The full
  # path_id ("gcp-cloudbuild-001") is used everywhere else (custom role IDs,
  # secret names, labels, output messages), but service account account_id
  # values need a shortened form to stay under the limit across all
  # environment name lengths (prod/dev/operations).
  sa_id_prefix = "cb001"
  # Determine the IAM member string for whoever ran terraform apply.
  # google_client_openid_userinfo returns the ADC identity email; the member
  # prefix differs for human users vs service accounts.
  deployer_member = endswith(data.google_client_openid_userinfo.deployer.email, ".iam.gserviceaccount.com") ? "serviceAccount:${data.google_client_openid_userinfo.deployer.email}" : "user:${data.google_client_openid_userinfo.deployer.email}"
}

# Auto-detect the deployer's identity so we can grant them impersonation
# rights on the starting SA — no user-supplied email needed, no static key.
data "google_client_openid_userinfo" "deployer" {
  provider = google.prod
}

# -----------------------------------------------------------------------------
# Required APIs
# -----------------------------------------------------------------------------

resource "google_project_service" "cloudbuild" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "cloudbuild.googleapis.com"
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

# -----------------------------------------------------------------------------
# Starting Service Account (attacker's initial identity - no project role)
# -----------------------------------------------------------------------------

resource "google_service_account" "starting_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-start"
  display_name = "Pathfinding Labs - ${var.environment} - cloudbuild-actas-create - Starting SA"
}

# Grant the deployer serviceAccountTokenCreator on starting_sa so demo scripts
# can impersonate it with --impersonate-service-account. No static key is
# created — this works even when org policy blocks SA key creation.
resource "google_service_account_iam_member" "starting_sa_deployer_impersonation" {
  provider           = google.prod
  service_account_id = google_service_account.starting_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.deployer_member
}

# -----------------------------------------------------------------------------
# Target Service Account (privileged - holds roles/owner on the project)
# -----------------------------------------------------------------------------

resource "google_service_account" "target_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-target"
  display_name = "Pathfinding Labs - ${var.environment} - cloudbuild-actas-create - Target SA (privileged)"
}

# The target SA's own privilege - what makes running a Cloud Build as it
# valuable.
resource "google_project_iam_member" "target_sa_admin_role" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# -----------------------------------------------------------------------------
# Vulnerable grant #1: Core attack permissions (minimum required for the
# Cloud Build actAs technique)
# -----------------------------------------------------------------------------
# The GCP analog of iam:PassRole + compute:CreateBuild-style escalation:
# the starting SA can submit a Cloud Build build pinned to run as the
# privileged target SA. Minimal CUSTOM role — never roles/iam.serviceAccountUser
# (which bundles actAs with other permissions) and never roles/cloudbuild.builds.editor
# (which bundles far more than create/get).
#
# Required set:
#   - iam.serviceAccounts.actAs  — required at build submission time when the
#                                  build specifies a custom serviceAccount
#                                  (the GCP analog of iam:PassRole; actas_required).
#                                  Lives in its own role bound ONLY on
#                                  target_sa (sa_actas_minimal below)
#   - cloudbuild.builds.create   — submit a new Cloud Build build
#   - cloudbuild.builds.get      — poll the build's status and retrieve log
#                                  details to know when the build step finishes
#                                  and the token is available in Cloud Logging

resource "google_project_iam_custom_role" "sa_actas_minimal" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_sa_actas_min"
  title       = "Pathfinding Labs - Minimal SA ActAs"
  description = "Grants only iam.serviceAccounts.actAs - the single permission needed to attach a service account identity to a new Cloud Build build (options.serviceAccount). Bound on target_sa only, never at project level."
  permissions = ["iam.serviceAccounts.actAs"]
}

# THE VULNERABILITY (part 1, SA-scoped): starting_sa holds
# iam.serviceAccounts.actAs on target_sa ONLY, allowing it to submit a Cloud
# Build build pinned to run as target_sa. Bound on the target SA rather than at
# project level so starting_sa cannot act as any other SA in the project.
resource "google_service_account_iam_member" "vulnerable_actas_grant" {
  provider           = google.prod
  service_account_id = google_service_account.target_sa.name
  role               = google_project_iam_custom_role.sa_actas_minimal.id
  member             = "serviceAccount:${google_service_account.starting_sa.email}"
}

resource "google_project_iam_custom_role" "cb_build_required" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_cb_build_req"
  title       = "Pathfinding Labs - CB Build (Required)"
  description = "Core technique (excl. actAs on target_sa): cloudbuild.builds.create to submit a build pinned to target_sa; cloudbuild.builds.get to poll status. Demo token-readback and gcloud-mechanic perms live in the helpful role."
  permissions = [
    "cloudbuild.builds.create",
    "cloudbuild.builds.get",
  ]
}

# THE VULNERABILITY (part 2, project-scoped): starting_sa holds the Cloud Build
# create permission at project level. Combined with part 1 (actAs on target_sa),
# this lets it submit a build pinned to target_sa, whose build steps run the
# attacker's payload as target_sa.
resource "google_project_iam_member" "vulnerable_cb_build_required_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cb_build_required.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# Vulnerable grant #2: helpful permissions (gcloud mechanics + recon)
# -----------------------------------------------------------------------------
# NOT part of the modeled vulnerability and NOT needed by the raw Cloud Build
# API for the core exploitation step. Two groups:
#
#   1. gcloud CLI mechanics — needed only by `gcloud builds submit`:
#        - resourcemanager.projects.get — gcloud calls Projects.Get
#                                        unconditionally before submitting;
#                                        not needed with the raw API
#
#   2. Demo-payload mechanics — how THIS demo reads the token back:
#        - logging.logEntries.list  — read target_sa's token from Cloud Logging
#                                   after the build step prints it to stdout
#
#   3. Recon permissions:
#        - iam.serviceAccounts.list / getIamPolicy — enumerate service
#                                   accounts and their actAs grants to find
#                                   the target
resource "google_project_iam_custom_role" "cb_build_helpful" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_cb_build_help"
  title       = "Pathfinding Labs - CB Build (Helpful: gcloud mechanics + recon)"
  description = "Helpful perms (scenario.yaml permissions.helpful): gcloud-mechanic (resourcemanager.projects.get), demo-payload mechanics (logging.logEntries.list log-exfil readback), recon. Needed by the demo, not the core technique."
  permissions = [
    "logging.logEntries.list",
    "resourcemanager.projects.get",
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
  ]
}

resource "google_project_iam_member" "vulnerable_cb_build_helpful_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cb_build_helpful.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# CTF Flag Resource (to-admin pattern: Secret Manager secret)
# -----------------------------------------------------------------------------
# roles/owner (held by target_sa above) includes secretmanager.versions.access,
# so running as target_sa is sufficient to read this flag — no extra grant needed.

resource "google_secret_manager_secret" "flag" {
  provider  = google.prod
  project   = var.project_id
  secret_id = "pl-${local.path_id}-flag"

  labels = {
    environment = var.environment
    scenario    = "cloudbuild-actas-create"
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
