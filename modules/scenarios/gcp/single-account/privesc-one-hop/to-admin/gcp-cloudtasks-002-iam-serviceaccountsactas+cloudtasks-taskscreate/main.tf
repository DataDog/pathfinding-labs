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
  path_id         = "gcp-cloudtasks-002"
  sa_id_prefix    = "ct002"
  env             = var.environment
  deployer_member = endswith(data.google_client_openid_userinfo.deployer.email, ".iam.gserviceaccount.com") ? "serviceAccount:${data.google_client_openid_userinfo.deployer.email}" : "user:${data.google_client_openid_userinfo.deployer.email}"
}

# ----- APIs -----

resource "google_project_service" "cloudtasks" {
  provider           = google.prod
  project            = var.project_id
  service            = "cloudtasks.googleapis.com"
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

# ----- Pre-created Cloud Tasks Queue -----

# Unlike gcp-cloudtasks-001, the queue already exists. The starting SA does NOT
# hold cloudtasks.queues.create; it can only enqueue tasks on THIS queue via a
# queue-scoped cloudtasks.tasks.create binding (see below).
resource "google_cloud_tasks_queue" "target_queue" {
  provider = google.prod
  project  = var.project_id
  name     = "pl-${local.env}-${local.sa_id_prefix}-queue"
  location = var.region

  depends_on = [google_project_service.cloudtasks]
}

# ----- Service Accounts -----

resource "google_service_account" "starting_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${local.env}-${local.sa_id_prefix}-start"
  display_name = "pl - ${local.path_id} - starting SA"

  depends_on = [google_project_service.cloudtasks]
}

resource "google_service_account" "target_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${local.env}-${local.sa_id_prefix}-target"
  display_name = "pl - ${local.path_id} - target SA"

  depends_on = [google_project_service.cloudtasks]
}

# Target SA gets roles/owner (the prize the attack mutates IAM to reach)
resource "google_project_iam_member" "target_sa_owner" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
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

# cloudtasks.tasks.create — the required technique minimum, bound QUEUE-SCOPED
# (on the queue resource), NOT at project level. The lower-privilege variant:
# no cloudtasks.queues.create, no project-level Cloud Tasks role.
resource "google_project_iam_custom_role" "task_create_req" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_task_create_req"
  title       = "pl - ${local.path_id} - task create req"
  permissions = ["cloudtasks.tasks.create"]
}

# Helpful mechanics + recon
resource "google_project_iam_custom_role" "help" {
  provider = google.prod
  project  = var.project_id
  role_id  = "${replace(local.path_id, "-", "_")}_help"
  title    = "pl - ${local.path_id} - help"
  permissions = [
    "cloudtasks.queues.list",
    "cloudtasks.queues.get",
    "cloudtasks.tasks.list",
    "resourcemanager.projects.getIamPolicy",
    "resourcemanager.projects.get",
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
  ]
}

# ----- IAM Bindings -----

# actAs on target_sa — SA-scoped (one half of the core vulnerability)
resource "google_service_account_iam_member" "starting_sa_actas_target" {
  provider           = google.prod
  service_account_id = google_service_account.target_sa.name
  role               = google_project_iam_custom_role.actas_min.name
  member             = "serviceAccount:${google_service_account.starting_sa.email}"
}

# cloudtasks.tasks.create on the QUEUE resource (queue-scoped) — the other half
# of the core vulnerability. Bound on the queue, not at project level.
resource "google_cloud_tasks_queue_iam_member" "starting_sa_task_create_on_queue" {
  provider = google.prod
  project  = var.project_id
  location = google_cloud_tasks_queue.target_queue.location
  name     = google_cloud_tasks_queue.target_queue.name
  role     = google_project_iam_custom_role.task_create_req.name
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
