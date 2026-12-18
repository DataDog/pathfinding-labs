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

locals {
  path_id         = "gcp-compute-001"
  sa_id_prefix    = "cmp001"
  env             = var.environment
  deployer_member = endswith(data.google_client_openid_userinfo.deployer.email, ".iam.gserviceaccount.com") ? "serviceAccount:${data.google_client_openid_userinfo.deployer.email}" : "user:${data.google_client_openid_userinfo.deployer.email}"
}

# ----- APIs -----

resource "google_project_service" "compute" {
  provider           = google.prod
  project            = var.project_id
  service            = "compute.googleapis.com"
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

  depends_on = [google_project_service.compute]
}

resource "google_service_account" "target_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${local.env}-${local.sa_id_prefix}-target"
  display_name = "pl - ${local.path_id} - target SA"

  depends_on = [google_project_service.compute]
}

# Target SA gets roles/owner — the prize. The VM's startup script runs AS this SA
# (read from the GCE metadata endpoint) and calls projects.setIamPolicy to grant
# starting_sa roles/owner. roles/owner also natively includes
# secretmanager.versions.access, so no separate secretAccessor grant is needed.
resource "google_project_iam_member" "target_sa_owner" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# ----- Custom Roles -----

# actAs minimum — bound on target_sa (SA-scoped), not at project level.
# This is the core vulnerable grant (the GCP analog of iam:PassRole): it lets
# starting_sa attach target_sa to a VM it creates.
resource "google_project_iam_custom_role" "actas_min" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_sa_actas_min"
  title       = "pl - ${local.path_id} - actAs min"
  permissions = ["iam.serviceAccounts.actAs"]
}

# Required — Compute Engine VM-create technique minimum at project level.
# Phase A intentionally broad; scenario-permission-isolator-gcp trims later.
resource "google_project_iam_custom_role" "req" {
  provider = google.prod
  project  = var.project_id
  role_id  = "${replace(local.path_id, "-", "_")}_req"
  title    = "pl - ${local.path_id} - req"
  permissions = [
    "compute.instances.create",
    "compute.instances.setServiceAccount",
    "compute.instances.setMetadata",
    "compute.disks.create",
    "compute.subnetworks.use",
    "compute.subnetworks.useExternalIp",
  ]
}

# Helpful — gcloud mechanics + recon. Mirrors scenario.yaml permissions.helpful.
resource "google_project_iam_custom_role" "help" {
  provider = google.prod
  project  = var.project_id
  role_id  = "${replace(local.path_id, "-", "_")}_help"
  title    = "pl - ${local.path_id} - help"
  permissions = [
    "compute.instances.get",
    "compute.instances.list",
    "compute.zones.list",
    "resourcemanager.projects.getIamPolicy",
    "resourcemanager.projects.get",
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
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
resource "google_project_iam_member" "starting_sa_req" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.req.name
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# Helpful role at project level
resource "google_project_iam_member" "starting_sa_help" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.help.name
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
