terraform {
  required_providers {
    google = {
      source                = "hashicorp/google"
      configuration_aliases = [google.prod]
    }
  }
}

locals {
  path_id = "gcp-cloudfunctionsv1-001"
  # google_service_account.account_id is capped at 30 characters; use a short prefix.
  sa_id_prefix    = "cfv1001"
  deployer_member = endswith(data.google_client_openid_userinfo.deployer.email, ".iam.gserviceaccount.com") ? "serviceAccount:${data.google_client_openid_userinfo.deployer.email}" : "user:${data.google_client_openid_userinfo.deployer.email}"
}

# Auto-detect the deployer identity (ADC) so demo scripts can impersonate the starting SA.
data "google_client_openid_userinfo" "deployer" {
  provider = google.prod
}

# -----------------------------------------------------------------------------
# APIs. Gen1 Cloud Functions build via Cloud Build + Artifact Registry + GCS;
# gen1 is NOT backed by Cloud Run, so the run API is not required.
# -----------------------------------------------------------------------------
resource "google_project_service" "cloudfunctions" {
  provider                   = google.prod
  service                    = "cloudfunctions.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}
resource "google_project_service" "cloudbuild" {
  provider                   = google.prod
  service                    = "cloudbuild.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}
resource "google_project_service" "artifactregistry" {
  provider                   = google.prod
  service                    = "artifactregistry.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}
resource "google_project_service" "storage" {
  provider                   = google.prod
  service                    = "storage.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}
resource "google_project_service" "secretmanager" {
  provider                   = google.prod
  service                    = "secretmanager.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}

# -----------------------------------------------------------------------------
# Starting (attacker) service account
# -----------------------------------------------------------------------------
resource "google_service_account" "starting_sa" {
  provider     = google.prod
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-start"
  display_name = "${local.path_id} starting SA"
  project      = var.project_id
}

# Grant the deployer serviceAccountTokenCreator on starting_sa so demo scripts
# can impersonate it (no static key).
resource "google_service_account_iam_member" "starting_sa_deployer_impersonation" {
  provider           = google.prod
  service_account_id = google_service_account.starting_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.deployer_member
}

# -----------------------------------------------------------------------------
# Target (runtime) service account - privileged, holds roles/owner. This is the
# account the malicious function RUNS as (serviceAccountEmail) and whose OAuth
# token the attacker exfiltrates. It is NOT used for the build.
# -----------------------------------------------------------------------------
resource "google_service_account" "target_sa" {
  provider     = google.prod
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-target"
  display_name = "${local.path_id} privileged target (runtime) SA"
  project      = var.project_id
}
resource "google_project_iam_member" "target_sa_admin_role" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# -----------------------------------------------------------------------------
# Build service account - a SEPARATE, NON-privileged account used only as the
# gen1 function's Cloud Build build service account (buildServiceAccount). It
# holds just the minimal permissions a gen1 build needs; stealing its token is
# worthless. This mirrors a realistic setup where the build identity and the
# runtime identity are different accounts (never the privileged owner).
# -----------------------------------------------------------------------------
resource "google_service_account" "build_sa" {
  provider     = google.prod
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-build"
  display_name = "${local.path_id} minimal Cloud Build build SA"
  project      = var.project_id
}
# Minimal build permissions. roles/cloudbuild.builds.builder alone fails to read
# the gcf-sources staging bucket, so storage.objectViewer is required too; the
# build also pushes the built image (artifactregistry.writer) and writes build
# logs (logging.logWriter).
resource "google_project_iam_member" "build_sa_cloudbuild" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/cloudbuild.builds.builder"
  member   = "serviceAccount:${google_service_account.build_sa.email}"
}
resource "google_project_iam_member" "build_sa_storage" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/storage.objectViewer"
  member   = "serviceAccount:${google_service_account.build_sa.email}"
}
resource "google_project_iam_member" "build_sa_artifactregistry" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/artifactregistry.writer"
  member   = "serviceAccount:${google_service_account.build_sa.email}"
}
resource "google_project_iam_member" "build_sa_logging" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/logging.logWriter"
  member   = "serviceAccount:${google_service_account.build_sa.email}"
}

# -----------------------------------------------------------------------------
# THE VULNERABILITY (part 1): starting_sa holds iam.serviceAccounts.actAs on BOTH
# the runtime/target SA (to attach it as serviceAccountEmail) AND the build SA
# (to pass it as buildServiceAccount). A gen1 deploy re-checks actAs on whichever
# account builds the function, so both grants are genuinely required.
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "sa_actas_minimal" {
  provider    = google.prod
  role_id     = "gcp_cloudfunctionsv1_001_actas"
  project     = var.project_id
  title       = "Pathfinding Labs - ${local.path_id} actAs (minimal)"
  description = "Only iam.serviceAccounts.actAs - attach a service account to a gen1 function as its runtime or Cloud Build build identity."
  permissions = ["iam.serviceAccounts.actAs"]
  stage       = "GA"
}
resource "google_service_account_iam_member" "vulnerable_actas_grant" {
  provider           = google.prod
  service_account_id = google_service_account.target_sa.name
  role               = google_project_iam_custom_role.sa_actas_minimal.id
  member             = "serviceAccount:${google_service_account.starting_sa.email}"
}
resource "google_service_account_iam_member" "vulnerable_actas_build_grant" {
  provider           = google.prod
  service_account_id = google_service_account.build_sa.name
  role               = google_project_iam_custom_role.sa_actas_minimal.id
  member             = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# THE VULNERABILITY (part 2): gen1 deploy + invoke permissions (raw-API minimum).
#   cloudfunctions.functions.create     - deploy the gen1 function
#   cloudfunctions.functions.call       - invoke via the CallFunction API (gen1
#                                         is not on Cloud Run, so no run.routes.invoke)
# (cloudfunctions.functions.sourceCodeSet is NOT here - it only gates generateUploadUrl
#  to stage source; an attacker can instead host the source archive in their own GCS
#  bucket and pass it as the function source, so it is helpful, not required. It lives
#  in the helpful role below.)
# (cloudfunctions.operations.get is NOT here - it only polls the deploy LRO, and a
#  gen1 function is invoked by name, so you can sleep and retry the call instead.
#  It lives in the helpful role below.)
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "cf_deploy_required" {
  provider    = google.prod
  role_id     = "gcp_cloudfunctionsv1_001_required"
  project     = var.project_id
  title       = "Pathfinding Labs - ${local.path_id} deploy+invoke (required)"
  description = "gen1 minimum: functions.create, functions.call (CallFunction invoke). Required at the raw API level regardless of tooling."
  permissions = [
    "cloudfunctions.functions.create",
    "cloudfunctions.functions.call",
  ]
  stage = "GA"
}
resource "google_project_iam_member" "vulnerable_cf_deploy_required_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cf_deploy_required.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# Helpful permissions (gcloud mechanics + recon) - NOT part of the modeled minimum.
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "cf_deploy_helpful" {
  provider    = google.prod
  role_id     = "gcp_cloudfunctionsv1_001_helpful"
  project     = var.project_id
  title       = "Pathfinding Labs - ${local.path_id} helpful (recon/gcloud)"
  description = "Not part of the modeled minimum: sourceCodeSet (gates generateUploadUrl; optional - host the source archive in your own GCS bucket instead), operations.get (polls the deploy LRO; optional - sleep and retry the invoke instead), gcloud functions deploy mechanics (functions.get, projects.get), plus recon to find the actAs targets."
  permissions = [
    "cloudfunctions.functions.sourceCodeSet",
    "cloudfunctions.operations.get",
    "cloudfunctions.functions.get",
    "resourcemanager.projects.get",
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
  ]
  stage = "GA"
}
resource "google_project_iam_member" "vulnerable_cf_deploy_helpful_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cf_deploy_helpful.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# CTF flag - readable once impersonating the owner target SA via the stolen token.
# -----------------------------------------------------------------------------
resource "google_secret_manager_secret" "flag" {
  provider  = google.prod
  secret_id = "pl-${local.sa_id_prefix}-flag"
  project   = var.project_id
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
