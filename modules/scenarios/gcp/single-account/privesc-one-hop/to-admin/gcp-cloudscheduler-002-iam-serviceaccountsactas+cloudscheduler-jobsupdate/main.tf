terraform {
  required_providers {
    google = {
      source                = "hashicorp/google"
      configuration_aliases = [google.prod]
    }
  }
}

data "google_client_openid_userinfo" "deployer" {
  provider = google.prod
}

data "google_project" "project" {
  provider   = google.prod
  project_id = var.project_id
}

locals {
  path_id      = "gcp-cloudscheduler-002"
  sa_id_prefix = "cs002"
  env          = var.environment
  deployer_member = endswith(data.google_client_openid_userinfo.deployer.email, ".iam.gserviceaccount.com") ? "serviceAccount:${data.google_client_openid_userinfo.deployer.email}" : "user:${data.google_client_openid_userinfo.deployer.email}"
}

# ----- APIs -----

resource "google_project_service" "cloudscheduler" {
  provider           = google.prod
  project            = var.project_id
  service            = "cloudscheduler.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "secretmanager" {
  provider           = google.prod
  project            = var.project_id
  service            = "secretmanager.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "logging" {
  provider           = google.prod
  project            = var.project_id
  service            = "logging.googleapis.com"
  disable_on_destroy = false
}

# ----- Service Accounts -----

resource "google_service_account" "starting_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${local.env}-${local.sa_id_prefix}-start"
  display_name = "pl - ${local.path_id} - starting SA"

  depends_on = [google_project_service.cloudscheduler]
}

resource "google_service_account" "target_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${local.env}-${local.sa_id_prefix}-target"
  display_name = "pl - ${local.path_id} - target SA"

  depends_on = [google_project_service.cloudscheduler]
}

# Target SA gets roles/owner
resource "google_project_iam_member" "target_sa_owner" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# ----- Victim Cloud Scheduler Job (created by Terraform; attacker will update it) -----
# A benign job that runs once per year as a GET request to Cloud Resource Manager.
# In a real environment this would be a legitimate scheduled task.
# The attacker will update its httpTarget to call setIamPolicy instead.

resource "google_cloud_scheduler_job" "victim_job" {
  provider = google.prod
  project  = var.project_id
  region   = var.region
  name     = "pl-cs002-victim-job-${var.resource_suffix}"
  schedule = "0 0 1 1 *"
  time_zone = "UTC"
  description = "Legitimate annual cloud audit job (pl - gcp-cloudscheduler-002)"

  http_target {
    http_method = "GET"
    uri         = "https://cloudresourcemanager.googleapis.com/v1/projects/${var.project_id}"

    oauth_token {
      service_account_email = google_service_account.target_sa.email
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }

  depends_on = [
    google_project_service.cloudscheduler,
    google_project_iam_member.target_sa_owner,
  ]
}

# ----- Custom Roles -----

# actAs minimum — bound on target_sa (SA-scoped), not at project level
resource "google_project_iam_custom_role" "actas_min" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_sa_actas_min"
  title       = "pl - ${local.path_id} - actAs min"
  permissions = ["iam.serviceAccounts.actAs"]
}

# Cloud Scheduler jobs.update + jobs.get — the technique minimum at project level
resource "google_project_iam_custom_role" "cs_update_req" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_cs_update_req"
  title       = "pl - ${local.path_id} - cs update req"
  permissions = [
    "cloudscheduler.jobs.get",
    "cloudscheduler.jobs.update",
  ]
}

# Helpful mechanics + recon
resource "google_project_iam_custom_role" "cs_update_help" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_cs_update_help"
  title       = "pl - ${local.path_id} - cs update help"
  permissions = [
    "cloudscheduler.jobs.list",
    "cloudscheduler.jobs.run",
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
    "resourcemanager.projects.get",
    "resourcemanager.projects.getIamPolicy",
  ]
}

# ----- IAM Bindings -----

# actAs on target_sa — SA-scoped (the core vulnerability)
resource "google_service_account_iam_member" "starting_sa_actas_target" {
  provider           = google.prod
  service_account_id = google_service_account.target_sa.name
  role               = google_project_iam_custom_role.actas_min.name
  member             = "serviceAccount:${google_service_account.starting_sa.email}"
}

# Required role at project level
resource "google_project_iam_member" "starting_sa_cs_update" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cs_update_req.name
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# Helpful role at project level
resource "google_project_iam_member" "starting_sa_cs_help" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cs_update_help.name
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# Deployer gets serviceAccountTokenCreator on starting_sa (no static keys)
resource "google_service_account_iam_member" "deployer_token_creator" {
  provider           = google.prod
  service_account_id = google_service_account.starting_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.deployer_member
}

# ----- CTF Flag -----

resource "google_secret_manager_secret" "flag" {
  provider  = google.prod
  project   = var.project_id
  secret_id = "pl-${local.path_id}-flag"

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
