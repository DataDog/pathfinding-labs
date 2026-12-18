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
  path_id = "gcp-cloudrunservicefunctions-002"
  # google_service_account.account_id is capped at 30 characters. The full
  # path_id ("gcp-cloudrunservicefunctions-002") is used everywhere else (custom role
  # IDs, GCS bucket/secret names, labels, output messages), but service
  # account account_id values need a shortened form to stay under the limit
  # across all environment name lengths (prod/dev/operations).
  sa_id_prefix = "cf002"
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
# NOTE: run.googleapis.com is enabled here because Cloud Functions gen2 is
# backed by Cloud Run under the hood — the project must have the Cloud Run API
# enabled for gen2 deployments to succeed at all. This is project-level API
# enablement, NOT an IAM permission granted to starting_sa. starting_sa is
# given run.routes.invoke so it can invoke the updated function's HTTPS
# endpoint; the Cloud Functions v2 control plane deploys and manages the
# underlying Cloud Run service via its own internal service agent.

resource "google_project_service" "cloudfunctions" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "cloudfunctions.googleapis.com"
  disable_on_destroy         = false
  disable_dependent_services = false
}

resource "google_project_service" "run" {
  provider                   = google.prod
  project                    = var.project_id
  service                    = "run.googleapis.com"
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
# Starting Service Account (attacker's initial identity — no project role)
# -----------------------------------------------------------------------------

resource "google_service_account" "starting_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-start"
  display_name = "Pathfinding Labs - ${var.environment} - cloudfunctions-functionsupdate - Starting SA"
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
# Target Service Account (privileged — holds roles/owner on the project)
# -----------------------------------------------------------------------------

resource "google_service_account" "target_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-target"
  display_name = "Pathfinding Labs - ${var.environment} - cloudfunctions-functionsupdate - Target SA (privileged)"
}

# The target SA's own privilege — what makes running a function as it valuable.
resource "google_project_iam_member" "target_sa_admin_role" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# Build Service Account (separate, non-privileged) — the victim builds as this
# (buildConfig.serviceAccount); it holds only the minimal Cloud Build permissions.
# A gen2 code update rebuilds and re-checks actAs on the build identity too.
resource "google_service_account" "build_sa" {
  provider     = google.prod
  project      = var.project_id
  account_id   = "pl-${var.environment}-${local.sa_id_prefix}-build"
  display_name = "Pathfinding Labs - ${var.environment} - cloudrunservicefunctions-functionsupdate - minimal build SA"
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

# Minimal custom role scoped to exactly the permission the attack needs: actAs,
# bound on BOTH the runtime target SA and the build SA (a gen2 update re-checks
# both). roles/iam.serviceAccountUser bundles extra permissions — grant only actAs.
resource "google_project_iam_custom_role" "sa_actas_minimal" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_sa_actas_min"
  title       = "Pathfinding Labs - Minimal SA ActAs"
  description = "Grants only iam.serviceAccounts.actAs - attach a service account as the function's runtime or Cloud Build build identity on an update."
  permissions = ["iam.serviceAccounts.actAs"]
}

# -----------------------------------------------------------------------------
# Vulnerable grant #1: Core attack permissions (raw API minimum)
# -----------------------------------------------------------------------------
# Required regardless of tooling — the raw Cloud Functions v2 REST API cannot
# complete the attack without these:
#   - cloudfunctions.functions.update    — replace the function's code/config
# (cloudfunctions.functions.sourceCodeSet only gates generateUploadUrl to stage
#  a new source archive; an attacker can instead host the archive in their own
#  GCS bucket and pass it as the function source, so it is helpful, not required
#  — it moved to the helpful role below.)
#   - cloudfunctions.operations.get      — poll the update LRO until ACTIVE
#                                          (gen2 updates are async; no way to
#                                          know the function is ready without it)
#   - run.routes.invoke                  — invoke the gen2 function's HTTPS
#                                          endpoint; gen2 HTTP auth goes through
#                                          Cloud Run IAM, not the CF API —
#                                          caller needs run.routes.invoke unless
#                                          the service allows unauthenticated
#
# GCP's UpdateFunction API always checks iam.serviceAccounts.actAs on the
# function's existing build SA and runtime SA — even for code-only updates.
# Both SAs are target_sa, so actAs on target_sa is required (granted separately
# via google_service_account_iam_member.vulnerable_actas_grant below).
# The distinction from cf-001 (create): attacker targets an EXISTING function
# already running as target_sa — only functions.update is needed, not create.
resource "google_project_iam_custom_role" "cf_update_required" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "gcp_cloudrunservicefunctions_002_cf_update_req"
  title       = "Pathfinding Labs - CF Update (Required)"
  description = "Core attack permissions: functions.update. Required at the raw API level regardless of tooling. sourceCodeSet (gates generateUploadUrl) and operations.get (LRO poll) moved to helpful role — sourceCodeSet is substitutable by hosting source in an attacker-owned GCS bucket, and the startup-thread exfil fires at deploy time without polling."
  permissions = [
    "cloudfunctions.functions.update",
  ]
}

resource "google_project_iam_member" "vulnerable_cf_update_required_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cf_update_required.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# -----------------------------------------------------------------------------
# Vulnerable grant #2: helpful permissions (gcloud mechanics + recon)
# -----------------------------------------------------------------------------
# NOT part of the modeled vulnerability and NOT needed by the raw Cloud
# Functions v2 REST API (--api-only mode). Two groups:
#
#   1. gcloud CLI mechanics — gcloud functions deploy issues extra preflight
#      calls beyond the raw API. Specifying --build-service-account eliminates
#      four of the seven original gcloud-mechanic permissions (debug trace
#      confirmed), leaving two irreducible mechanics (granted here):
#        - cloudfunctions.functions.get  — gcloud always calls GetFunction
#                                          before submitting (read current config)
#        - resourcemanager.projects.get  — gcloud calls GET /v1/projects/{id}
#                                          unconditionally on every deploy
#      Eliminated by --build-service-account (do NOT add here):
#        cloudbuild.builds.get, resourcemanager.projects.getIamPolicy,
#        run.services.getIamPolicy, run.services.setIamPolicy
#
#   2. Recon — the read permissions the starting SA needs to find the victim
#      function and the privileged SA it runs as (an attacker impersonating
#      starting_sa, a learner, or the online-mode shell prepopulated as
#      starting_sa). Mirrors scenario.yaml permissions.helpful.
resource "google_project_iam_custom_role" "cf_update_helpful" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "gcp_cloudrunservicefunctions_002_cf_update_help"
  title       = "Pathfinding Labs - CF Update (Helpful: gcloud mechanics + recon)"
  description = "Helpful permissions matching scenario.yaml permissions.helpful: sourceCodeSet (gates generateUploadUrl — substitutable by hosting source in an attacker-owned GCS bucket), gcloud mechanics (functions.get, projects.get), LRO poll convenience (operations.get), demo exfil-readback (logging.logEntries.list), the --invoke trigger (run.routes.invoke), plus recon. Not part of the modeled vulnerability."
  permissions = [
    # sourceCodeSet — gates generateUploadUrl to stage a new source archive;
    # substitutable by hosting the archive in an attacker-owned GCS bucket, so helpful not required
    "cloudfunctions.functions.sourceCodeSet",
    # gcloud functions deploy mechanics — gcloud-only, not needed by the raw CF v2 API
    "cloudfunctions.functions.get",
    "resourcemanager.projects.get",
    # LRO poll — convenient for waiting on the async update LRO; the technique
    # completes without it (startup-thread exfil fires at deploy time regardless).
    "cloudfunctions.operations.get",
    # Demo exfil-readback (DEFAULT no-invoke mode): the new revision's startup
    # thread prints target_sa's token to Cloud Run logs; the demo reads it back
    # with logging.logEntries.list. Not core — an out-of-band egress payload needs none.
    "logging.logEntries.list",
    # Invoke trigger (--invoke mode ONLY): invoking the private function needs
    # run.routes.invoke. NOT required by default — the deploy-time startup thread
    # already exfiltrates with no invocation.
    "run.routes.invoke",
    # Recon — enumerate service accounts, inspect their IAM bindings, and
    # list existing Cloud Functions to find the privileged victim function
    "iam.serviceAccounts.list",
    "iam.serviceAccounts.getIamPolicy",
    "cloudfunctions.functions.list"
  ]
}

resource "google_project_iam_member" "vulnerable_cf_update_helpful_grant" {
  provider = google.prod
  project  = var.project_id
  role     = google_project_iam_custom_role.cf_update_helpful.id
  member   = "serviceAccount:${google_service_account.starting_sa.email}"
}

# THE VULNERABILITY: starting_sa holds actAs on BOTH target_sa (runtime) and
# build_sa (build), via a minimal custom role granting iam.serviceAccounts.actAs
# only, AND can update existing Cloud Functions. The victim runs as target_sa and
# builds as build_sa. A gen2 code update re-checks actAs on both, so by updating
# the code the attacker turns the existing privileged function into a
# metadata-server token exfiltrator — needing actAs on both accounts.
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
# Pre-deployed victim Cloud Function (the "existing prod function" the attacker
# will hijack — Terraform deploys it with benign hello-world code)
# -----------------------------------------------------------------------------

# GCS bucket to stage the hello-world source zip during initial deployment.
# The bucket name includes project_id to ensure global uniqueness while
# remaining identifiable.
resource "google_storage_bucket" "source" {
  provider                    = google.prod
  project                     = var.project_id
  name                        = "pl-cf002-src-${var.project_id}-${var.resource_suffix}"
  location                    = var.region
  uniform_bucket_level_access = true
  force_destroy               = true

  labels = {
    environment = var.environment
    scenario    = "cloudfunctions-functionsupdate"
    purpose     = "function-source-staging"
  }

  depends_on = [google_project_service.storage]
}

# Benign hello-world source for the victim function. The attacker replaces
# this with a token-exfiltration payload during the attack.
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
    content  = "functions-framework==3.*\n"
    filename = "requirements.txt"
  }
}

# Upload the hello-world zip to the staging bucket so Cloud Functions can
# use it as the initial build source.
resource "google_storage_bucket_object" "victim_source" {
  provider = google.prod
  name     = "victim-hello-world-${var.resource_suffix}.zip"
  bucket   = google_storage_bucket.source.name
  source   = data.archive_file.victim_source.output_path
}

# The victim's initial build runs as the minimal build_sa, which needs its IAM
# grants PROPAGATED first — otherwise the build is denied access to the managed
# gcf-sources bucket (project-level storage.objectViewer is sufficient but not
# instantaneous). Wait for propagation before deploying the victim.
resource "time_sleep" "wait_build_sa_iam" {
  depends_on = [
    google_project_iam_member.build_sa_cloudbuild,
    google_project_iam_member.build_sa_storage,
    google_project_iam_member.build_sa_artifactregistry,
    google_project_iam_member.build_sa_logging,
  ]
  create_duration = "90s"
}

# The victim 2nd-gen Cloud Function. This represents the "existing production
# function" in the scenario — it runs as target_sa from the moment it is
# deployed by Terraform. The attacker only needs to replace its code.
resource "google_cloudfunctions2_function" "victim" {
  provider = google.prod
  project  = var.project_id
  name     = "pl-cf002-victim-${var.resource_suffix}"
  location = var.region

  labels = {
    environment = var.environment
    scenario    = "cloudfunctions-functionsupdate"
    purpose     = "victim-function"
  }

  build_config {
    runtime     = "python312"
    entry_point = "hello_world"

    source {
      storage_source {
        bucket = google_storage_bucket.source.name
        object = google_storage_bucket_object.victim_source.name
      }
    }

    # Build identity = the separate minimal build_sa (NOT the privileged target).
    service_account = "projects/${var.project_id}/serviceAccounts/${google_service_account.build_sa.email}"
  }

  service_config {
    min_instance_count = 0
    max_instance_count = 1
    available_memory   = "128Mi"
    timeout_seconds    = 60
    # Runtime identity = the privileged target_sa (whose token is stolen).
    service_account_email = google_service_account.target_sa.email
    ingress_settings      = "ALLOW_ALL"
  }

  depends_on = [
    google_project_service.cloudfunctions,
    google_project_service.run,
    google_project_service.cloudbuild,
    google_project_service.artifactregistry,
    google_project_service.storage,
    google_project_iam_member.target_sa_admin_role,
    time_sleep.wait_build_sa_iam,
  ]
}

# -----------------------------------------------------------------------------
# CTF Flag Resource (to-admin pattern: Secret Manager secret)
# -----------------------------------------------------------------------------
# roles/owner (held by target_sa) includes secretmanager.versions.access,
# so running as target_sa is sufficient to read this flag — no extra grant needed.

resource "google_secret_manager_secret" "flag" {
  provider  = google.prod
  project   = var.project_id
  secret_id = "pl-${local.path_id}-flag"

  labels = {
    environment = var.environment
    scenario    = "cloudfunctions-functionsupdate"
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

