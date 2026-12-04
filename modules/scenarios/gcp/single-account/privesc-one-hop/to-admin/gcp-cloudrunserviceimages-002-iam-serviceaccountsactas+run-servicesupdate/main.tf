terraform {
  required_providers {
    google = {
      source                = "hashicorp/google"
      configuration_aliases = [google.prod]
    }
  }
}

locals {
  path_id = "gcp-cloudrunserviceimages-002"
  # google_service_account.account_id is capped at 30 characters; use a short
  # prefix for SA account_ids while the full path_id is used elsewhere.
  sa_id_prefix    = "cri002"
  deployer_member = endswith(data.google_client_openid_userinfo.deployer.email, ".iam.gserviceaccount.com") ? "serviceAccount:${data.google_client_openid_userinfo.deployer.email}" : "user:${data.google_client_openid_userinfo.deployer.email}"
}

data "google_client_openid_userinfo" "deployer" {
  provider = google.prod
}

# -----------------------------------------------------------------------------
# Required APIs
# -----------------------------------------------------------------------------
# Deliberately NOT enabled: cloudbuild.googleapis.com / artifactregistry.
# This image path involves no Cloud Build — the attacker swaps in a PUBLIC
# Docker Hub image, which Cloud Run's service agent pulls server-side.
resource "google_project_service" "run" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "run.googleapis.com"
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

# -----------------------------------------------------------------------------
# Starting Service Account (attacker's initial identity - no project role)
# -----------------------------------------------------------------------------
resource "google_service_account" "starting_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-start"
  display_name = "Pathfinding Labs - ${var.environment} - cloudrun-image-update - Starting SA"
}

resource "google_service_account_iam_member" "starting_sa_deployer_impersonation" {
  provider           = google.prod
  service_account_id = google_service_account.starting_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.deployer_member
}

# -----------------------------------------------------------------------------
# Target Service Account (privileged - holds roles/owner on the project)
# This is the SA the VICTIM Cloud Run service already runs as. The attack
# hijacks the service's image while keeping (and inheriting) this identity.
# -----------------------------------------------------------------------------
resource "google_service_account" "target_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-target"
  display_name = "Pathfinding Labs - ${var.environment} - cloudrun-image-update - Target SA (privileged)"
}

resource "google_project_iam_member" "target_sa_admin_role" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# -----------------------------------------------------------------------------
# VICTIM Cloud Run service — the pre-existing resource the attacker hijacks.
# Deployed by the DEPLOYER (terraform/ADC, which holds actAs on target_sa) and
# runs as the privileged target_sa. Benign public image that simply serves
# HTTP so it passes Cloud Run's TCP startup probe. The attack UPDATES this
# service's image; it does NOT create a new one.
# -----------------------------------------------------------------------------
resource "google_cloud_run_v2_service" "victim" {
  provider            = google.prod
  project             = var.project_id
  name                = "pl-${local.sa_id_prefix}-victim-${var.resource_suffix}"
  location            = var.region
  deletion_protection = false
  ingress             = "INGRESS_TRAFFIC_ALL"

  template {
    service_account = google_service_account.target_sa.email
    scaling {
      max_instance_count = 1
    }
    containers {
      # Google's public Cloud Run sample container — serves HTTP on $PORT,
      # pulled server-side by the Cloud Run service agent, no AR perms for the
      # caller. Benign: the victim does nothing malicious until the attacker
      # swaps this image.
      image = "us-docker.pkg.dev/cloudrun/container/hello"
      resources {
        # Cloud Run v2 requires >=512Mi when CPU is always-allocated (the default).
        limits = {
          memory = "512Mi"
          cpu    = "1000m"
        }
      }
    }
  }

  depends_on = [
    google_project_service.run,
    google_project_iam_member.target_sa_admin_role,
  ]
}

# -----------------------------------------------------------------------------
# Vulnerable grant #1 (SA-scoped): iam.serviceAccounts.actAs on target_sa.
# Cloud Run enforces actAs on a service's CURRENT runtime SA for ANY update,
# including an image-only change — so the attacker needs actAs on target_sa
# even though it is not changing the service account. Minimal CUSTOM role,
# bound on target_sa only (never roles/iam.serviceAccountUser at project level).
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "sa_actas_minimal" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_sa_actas_min"
  title       = "Pathfinding Labs - Minimal SA ActAs"
  description = "Grants only iam.serviceAccounts.actAs - the single permission Cloud Run re-checks on the service's current runtime SA for any update. Bound on target_sa only."
  permissions = ["iam.serviceAccounts.actAs"]
}

resource "google_service_account_iam_member" "vulnerable_actas_grant" {
  provider           = google.prod
  service_account_id = google_service_account.target_sa.name
  role               = google_project_iam_custom_role.sa_actas_minimal.id
  member             = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# Vulnerable grant #2 (project-scoped): the core update permission.
# run.services.update lets starting_sa replace the victim service's image.
# run.operations.get polls the async update LRO (the demo waits on it, mirroring
# cloudrunserviceimages-001). With part 1 (actAs on target_sa) this lets starting_sa
# hijack the victim and run its payload as target_sa.
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "cr_update_required" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_cr_update_req"
  title       = "Pathfinding Labs - CR Update (Required)"
  description = "Core technique (excluding actAs, bound on target_sa): run.services.update to swap the victim's image. run.operations.get (LRO poll) moved to helpful role — the startup-thread exfil fires at deploy time without polling."
  permissions = [
    "run.services.update",
  ]
}

resource "google_project_iam_member" "vulnerable_cr_update_required_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cr_update_required.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# Vulnerable grant #3: helpful permissions (gcloud mechanics + demo + recon).
# NOT part of the modeled vulnerability. run.services.get reads the victim's
# current config before patching; logging.logEntries.list is the demo's token
# readback channel; run.routes.invoke triggers a fresh per-request exfil;
# the iam/run list perms are recon.
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "cr_update_helpful" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_cr_update_help"
  title       = "Pathfinding Labs - CR Update (Helpful: mechanics + recon)"
  description = "Helpful perms (scenario.yaml permissions.helpful): LRO poll convenience (run.operations.get), run.services.get (read current config / URL), logging.logEntries.list (log-exfil readback), run.routes.invoke (invoke trigger), recon. Needed by the demo, not the core technique."
  permissions = [
    # LRO poll — convenient for waiting on the async update LRO; the technique
    # completes without it (startup-thread exfil fires at deploy time regardless).
    "run.operations.get",
    "run.services.get",
    "logging.logEntries.list",
    "run.routes.invoke",
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
    "run.services.list",
  ]
}

resource "google_project_iam_member" "vulnerable_cr_update_helpful_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cr_update_helpful.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# CTF Flag Resource (to-admin pattern: Secret Manager secret)
# roles/owner (held by target_sa) includes secretmanager.versions.access.
# -----------------------------------------------------------------------------
resource "google_secret_manager_secret" "flag" {
  provider  = google.prod
  project   = var.project_id
  secret_id = "pl-${local.path_id}-flag"

  labels = {
    environment = var.environment
    scenario    = "cloudrun-image-update"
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
