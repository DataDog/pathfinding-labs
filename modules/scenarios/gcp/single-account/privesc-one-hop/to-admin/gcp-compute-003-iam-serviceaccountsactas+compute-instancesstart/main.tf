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
  path_id         = "gcp-compute-003"
  sa_id_prefix    = "cmp003"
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

# Target SA gets roles/owner — the prize. The pre-created VM has this SA attached.
# When the attacker injects a startup script and starts the stopped VM, the script
# runs AS this SA (token read from the GCE metadata endpoint) and calls
# projects.setIamPolicy to grant starting_sa roles/owner. roles/owner also natively
# includes secretmanager.versions.access, so no separate secretAccessor grant is needed.
resource "google_project_iam_member" "target_sa_owner" {
  provider = google.prod
  project  = var.project_id
  role     = "roles/owner"
  member   = "serviceAccount:${google_service_account.target_sa.email}"
}

# ----- Pre-created Target VM (STOPPED / TERMINATED) -----

# The existing stopped VM the attacker targets. It is created with target_sa attached
# and immediately stopped (desired_status = "TERMINATED"). compute.instances.start
# requires the instance to already be in TERMINATED/SUSPENDED state, so the lab must
# pre-provision it in that state — this is the key difference from the create variant.
resource "google_compute_instance" "target_vm" {
  provider     = google.prod
  project      = var.project_id
  name         = "pl-cmp003-target-vm"
  machine_type = "e2-micro"
  zone         = "${var.region}-a"

  # Pre-created, then stopped. The attacker injects a startup script via setMetadata
  # and starts it; the injected script executes on boot as the attached target_sa.
  desired_status = "TERMINATED"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    network = "default"
    access_config {
      # Ephemeral external IP so the on-boot startup script can reach
      # cloudresourcemanager.googleapis.com to call projects.setIamPolicy.
    }
  }

  service_account {
    email  = google_service_account.target_sa.email
    scopes = ["cloud-platform"]
  }

  labels = {
    environment = local.env
    scenario    = "gcp-compute-003"
    purpose     = "target-vm"
  }

  depends_on = [google_project_service.compute]
}

# ----- Custom Roles -----

# actAs minimum — bound on target_sa (SA-scoped), not at project level.
# This is the core vulnerable grant (the GCP analog of iam:PassRole): GCP enforces
# actAs asynchronously at setMetadata time on the SA attached to the target VM.
resource "google_project_iam_custom_role" "actas_min" {
  provider    = google.prod
  project     = var.project_id
  role_id     = "${replace(local.path_id, "-", "_")}_sa_actas_min"
  title       = "pl - ${local.path_id} - actAs min"
  permissions = ["iam.serviceAccounts.actAs"]
}

# Required — stopped-VM metadata-inject + start technique minimum at project level.
resource "google_project_iam_custom_role" "req" {
  provider = google.prod
  project  = var.project_id
  role_id  = "${replace(local.path_id, "-", "_")}_req"
  title    = "pl - ${local.path_id} - req"
  permissions = [
    "compute.instances.setMetadata",
    "compute.instances.start",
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
