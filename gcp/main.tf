terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 6.0"
    }
  }

  # Path is supplied at init time via `-backend-config=path=...` (plabs always
  # passes this cloud's canonical state path under ~/.plabs/state/), kept
  # entirely separate from the AWS root's state so GCP-only users never need
  # AWS credentials configured, and vice versa.
  backend "local" {}
}

locals {
  # Fall back to prod project when dev/ops projects are not configured,
  # allowing single-project mode to work without errors.
  effective_dev_project = coalesce(var.dev_project_id, var.prod_project_id)
  effective_ops_project = coalesce(var.operations_project_id, var.prod_project_id)
}

provider "google" {
  alias   = "prod"
  project = var.prod_project_id
  region  = var.gcp_region
}

provider "google-beta" {
  alias   = "prod"
  project = var.prod_project_id
  region  = var.gcp_region
}

provider "google" {
  alias   = "dev"
  project = local.effective_dev_project
  region  = var.gcp_region
}

provider "google" {
  alias   = "operations"
  project = local.effective_ops_project
  region  = var.gcp_region
}

# Random suffix for globally namespaced resources to prevent conflicts
resource "random_string" "resource_suffix" {
  length  = 6
  upper   = false
  lower   = true
  numeric = true
  special = false
}

##############################################################################
# ENVIRONMENT MODULES
##############################################################################

# Prod environment (enabled by default)
module "gcp_prod_environment" {
  count  = var.enable_gcp_prod_environment ? 1 : 0
  source = "../modules/environments/gcp"
  providers = {
    google = google.prod
  }
  environment_name = "prod"
  project_id       = var.prod_project_id
  resource_suffix  = random_string.resource_suffix.result
}

# Dev environment is optional (for cross-account scenarios)
module "gcp_dev_environment" {
  count  = var.enable_gcp_dev_environment ? 1 : 0
  source = "../modules/environments/gcp"
  providers = {
    google = google.dev
  }
  environment_name = "dev"
  project_id       = local.effective_dev_project
  resource_suffix  = random_string.resource_suffix.result
}

# Ops environment is optional (for cross-account scenarios)
module "gcp_ops_environment" {
  count  = var.enable_gcp_ops_environment ? 1 : 0
  source = "../modules/environments/gcp"
  providers = {
    google = google.operations
  }
  environment_name = "ops"
  project_id       = local.effective_ops_project
  resource_suffix  = random_string.resource_suffix.result
}

##############################################################################
# GCP SCENARIO MODULES
##############################################################################
# Scenario modules are added here as GCP contributions land — sourced from
# ../modules/scenarios/gcp/... and gated by their own enable_* boolean,
# following the same convention as the AWS root's scenario modules.

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudrunservicefunctions-001-iam-serviceaccountsactas+cloudfunctions-functionscreate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudrunservicefunctions-001-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudrunservicefunctions-002-cloudfunctions-functionsupdate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudrunservicefunctions-002-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudfunctionsv1-001-iam-serviceaccountsactas+cloudfunctions-functionscreate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudfunctionsv1-001-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudfunctionsv1-002-cloudfunctions-functionsupdate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudfunctionsv1-002-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudrunserviceimages-001-iam-serviceaccountsactas+run-servicescreate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudrunserviceimages-001-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudrunserviceimages-002-iam-serviceaccountsactas+run-servicesupdate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudrunserviceimages-002-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-iam-001-iam-serviceaccountsgetaccesstoken"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  flag_value      = lookup(var.scenario_flags, "gcp-iam-001-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-iam-002-iam-serviceaccountssetiampolicy"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  flag_value      = lookup(var.scenario_flags, "gcp-iam-002-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudbuild-001-iam-serviceaccountsactas+cloudbuild-buildscreate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudbuild-001-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudscheduler-001-iam-serviceaccountsactas+cloudscheduler-jobscreate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudscheduler-001-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudscheduler-002-iam-serviceaccountsactas+cloudscheduler-jobsupdate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudscheduler-002-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate" {
  count  = var.enable_gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-self-escalation/to-admin/gcp-iam-003-iam-rolesupdate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  flag_value      = lookup(var.scenario_flags, "gcp-iam-003-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudtasks-001-iam-serviceaccountsactas+cloudtasks-queuescreate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudtasks-001-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-compute-001-iam-serviceaccountsactas+compute-instancescreate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-compute-001-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-compute-002-iam-serviceaccountsactas+compute-instancesreset"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-compute-002-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-compute-003-iam-serviceaccountsactas+compute-instancesstart"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-compute-003-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-cloudtasks-002-iam-serviceaccountsactas+cloudtasks-taskscreate"

  providers = {
    google.prod = google.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-cloudtasks-002-to-admin", "flag{MISSING}")
}

module "gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate" {
  count  = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate ? 1 : 0
  source = "../modules/scenarios/gcp/single-account/privesc-one-hop/to-admin/gcp-inframanager-001-iam-serviceaccountsactas+config-deploymentscreate"

  providers = {
    google.prod      = google.prod
    google-beta.prod = google-beta.prod
  }

  project_id      = var.prod_project_id
  environment     = "prod"
  resource_suffix = random_string.resource_suffix.result
  region          = var.gcp_region
  flag_value      = lookup(var.scenario_flags, "gcp-inframanager-001-to-admin", "flag{MISSING}")
}
