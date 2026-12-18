terraform {
  required_providers {
    google = {
      source                = "hashicorp/google"
      configuration_aliases = [google.prod]
    }
    archive = {
      source = "hashicorp/archive"
    }
    time = {
      source = "hashicorp/time"
    }
  }
}

locals {
  path_id = "gcp-cloudfunctionsv1-002"
  # google_service_account.account_id is capped at 30 characters; use a short
  # prefix so prod/dev/operations environment names all fit.
  sa_id_prefix    = "cfv1002"
  deployer_member = endswith(data.google_client_openid_userinfo.deployer.email, ".iam.gserviceaccount.com") ? "serviceAccount:${data.google_client_openid_userinfo.deployer.email}" : "user:${data.google_client_openid_userinfo.deployer.email}"
}

# Auto-detect the deployer identity (ADC) so demo scripts can impersonate the
# starting SA without a static key.
data "google_client_openid_userinfo" "deployer" {
  provider = google.prod
}

# -----------------------------------------------------------------------------
# APIs. Gen1 Cloud Functions build via Cloud Build + Artifact Registry + GCS;
# gen1 is NOT backed by Cloud Run, so the run API is not required.
# -----------------------------------------------------------------------------
resource "google_project_service" "cloudfunctions" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "cloudfunctions.googleapis.com"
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
resource "google_project_service" "artifactregistry" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "artifactregistry.googleapis.com"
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

# -----------------------------------------------------------------------------
# Starting (attacker) service account — no project role of its own.
# -----------------------------------------------------------------------------
resource "google_service_account" "starting_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-start"
  display_name = "${local.path_id} starting SA"
}

resource "google_service_account_iam_member" "starting_sa_deployer_impersonation" {
  provider           = google.prod
  service_account_id = google_service_account.starting_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = local.deployer_member
}

# -----------------------------------------------------------------------------
# Target (runtime) service account - privileged, holds roles/owner. The victim
# function RUNS as this account (serviceAccountEmail) and its OAuth token is the
# prize. It is NOT used for the build.
# -----------------------------------------------------------------------------
resource "google_service_account" "target_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-target"
  display_name = "${local.path_id} privileged target (runtime) SA"
}
resource "google_project_iam_member" "target_sa_admin_role" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# -----------------------------------------------------------------------------
# Build service account - SEPARATE, non-privileged. The victim function BUILDS as
# this account (buildServiceAccount); it holds only the minimal Cloud Build
# permissions. Realistic: the build identity and the runtime identity differ.
# -----------------------------------------------------------------------------
resource "google_service_account" "build_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-build"
  display_name = "${local.path_id} minimal Cloud Build build SA"
}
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
# the runtime/target SA AND the build SA. A gen1 UpdateFunction that changes code
# re-checks actAs on the function's existing runtime AND build service account,
# so both grants are genuinely required to hijack the victim.
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "sa_actas_minimal" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "gcp_cloudfunctionsv1_002_actas"
  title       = "Pathfinding Labs - ${local.path_id} actAs (minimal)"
  description = "Only iam.serviceAccounts.actAs - re-attach a service account as the updated gen1 function's runtime or Cloud Build build identity."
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
# THE VULNERABILITY (part 2): gen1 update + invoke permissions (raw-API minimum).
#   cloudfunctions.functions.update      - replace the existing function's code
#   cloudfunctions.functions.call        - invoke via the CallFunction API (gen1
#                                          is not on Cloud Run, so no run.routes.invoke)
# (cloudfunctions.functions.sourceCodeSet is NOT here - it only gates generateUploadUrl
#  to stage source; an attacker can instead host the source archive in their own GCS
#  bucket and pass it as the function source, so it is helpful, not required. It lives
#  in the helpful role below.)
# (cloudfunctions.operations.get is NOT here - it only polls the update LRO, and a
#  gen1 function is invoked by name, so you can sleep and retry the call instead.
#  It lives in the helpful role below.)
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "cf_update_required" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "gcp_cloudfunctionsv1_002_required"
  title       = "Pathfinding Labs - ${local.path_id} update+invoke (required)"
  description = "gen1 minimum: functions.update, functions.call (CallFunction invoke). Required at the raw API level regardless of tooling."
  permissions = [
    "cloudfunctions.functions.update",
    "cloudfunctions.functions.call",
  ]
  stage = "GA"
}
resource "google_project_iam_member" "vulnerable_cf_update_required_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cf_update_required.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# Helpful permissions (gcloud mechanics + recon) - NOT part of the modeled minimum.
# -----------------------------------------------------------------------------
resource "google_project_iam_custom_role" "cf_update_helpful" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "gcp_cloudfunctionsv1_002_helpful"
  title       = "Pathfinding Labs - ${local.path_id} helpful (recon/gcloud)"
  description = "Not part of the modeled minimum: sourceCodeSet (gates generateUploadUrl; optional - host the source archive in your own GCS bucket instead), operations.get (polls the update LRO; optional - sleep and retry the invoke instead), gcloud functions deploy mechanics (functions.get, projects.get), plus recon to find the victim function and the SAs it uses."
  permissions = [
    "cloudfunctions.functions.sourceCodeSet",
    "cloudfunctions.operations.get",
    "cloudfunctions.functions.get",
    "resourcemanager.projects.get",
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
    "cloudfunctions.functions.list",
  ]
  stage = "GA"
}
resource "google_project_iam_member" "vulnerable_cf_update_helpful_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cf_update_helpful.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# Pre-deployed victim gen1 Cloud Function (the "existing prod function" the
# attacker hijacks). Terraform deploys it with benign hello-world code, running
# AND building as target_sa from the start. The attacker only replaces its code.
# -----------------------------------------------------------------------------
resource "google_storage_bucket" "source" {
  provider                    = google.prod
  project                     = var.project_id
  name                        = "pl-cfv1002-src-${var.project_id}-${var.resource_suffix}"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  labels = {
    environment = var.environment
    scenario    = "cloudfunctionsv1-functionsupdate"
    purpose     = "function-source-staging"
  }

  depends_on = [google_project_service.storage]
}

# Benign hello-world source for the victim gen1 function. gen1 Python functions
# take a flask.Request and return a response; no functions-framework needed.
data "archive_file" "victim_source" {
  type        = "zip"
  output_path = "${path.module}/.build/victim_source.zip"

  source {
    content  = <<-PY
    def hello_world(request):
        return ("Hello, World!", 200, {"Content-Type": "text/plain"})
    PY
    filename = "main.py"
  }

  source {
    content  = "\n"
    filename = "requirements.txt"
  }
}

resource "google_storage_bucket_object" "victim_source" {
  provider = google.prod
  name     = "victim-hello-world-${var.resource_suffix}.zip"
  bucket   = google_storage_bucket.source.name
  source   = data.archive_file.victim_source.output_path
}

# The victim's initial build runs as build_sa, which needs its minimal IAM grants
# to have PROPAGATED first — otherwise the gen1 build is denied access to the
# managed gcf-sources bucket (project-level storage.objectViewer is sufficient but
# not instantaneous). Wait for propagation before deploying the victim.
resource "time_sleep" "wait_build_sa_iam" {
  depends_on = [
    google_project_iam_member.build_sa_cloudbuild,
    google_project_iam_member.build_sa_storage,
    google_project_iam_member.build_sa_artifactregistry,
    google_project_iam_member.build_sa_logging,
  ]
  create_duration = "90s"
}

# The victim 1st-gen Cloud Function. It RUNS as the privileged target_sa and
# BUILDS as the separate minimal build_sa from the moment Terraform deploys it.
# The attacker replaces its code via UpdateFunction, which re-checks actAs on both.
resource "google_cloudfunctions_function" "victim" {
  provider              = google.prod
  project               = var.project_id
  region                = var.region
  name                  = "pl-cfv1002-victim-${var.resource_suffix}"
  runtime               = "python312"
  entry_point           = "hello_world"
  available_memory_mb   = 128
  timeout               = 60
  trigger_http          = true
  source_archive_bucket = google_storage_bucket.source.name
  source_archive_object = google_storage_bucket_object.victim_source.name

  # Runtime identity = privileged target_sa; build identity = separate minimal
  # build_sa. A gen1 code update re-checks actAs on BOTH, so the attacker needs
  # actAs on target_sa AND build_sa to hijack the function.
  service_account_email = google_service_account.target_sa.email
  build_service_account = "projects/${var.project_id}/serviceAccounts/${google_service_account.build_sa.email}"

  labels = {
    environment = var.environment
    scenario    = "cloudfunctionsv1-functionsupdate"
    purpose     = "victim-function"
  }

  depends_on = [
    google_project_service.cloudfunctions,
    google_project_service.cloudbuild,
    google_project_service.artifactregistry,
    google_project_service.storage,
    google_project_iam_member.target_sa_admin_role,
    time_sleep.wait_build_sa_iam,
  ]
}

# -----------------------------------------------------------------------------
# CTF flag - readable once impersonating the owner target SA via the stolen token.
# -----------------------------------------------------------------------------
resource "google_secret_manager_secret" "flag" {
  provider  = google.prod
  project   = var.project_id
  secret_id = "pl-${local.sa_id_prefix}-flag"

  labels = {
    environment = var.environment
    scenario    = "cloudfunctionsv1-functionsupdate"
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
