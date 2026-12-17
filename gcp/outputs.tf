output "resource_suffix" {
  description = "Random suffix used for globally namespaced resources"
  value       = random_string.resource_suffix.result
}

output "gcp_project_id" {
  description = "GCP project ID for the prod environment — used by demo scripts to look up the active project without re-reading terraform.tfvars"
  value       = var.prod_project_id
}

output "gcp_prod_environment" {
  description = "Admin cleanup and readonly service account details for the prod environment"
  value = var.enable_gcp_prod_environment ? {
    deployer_email                      = module.gcp_prod_environment[0].deployer_email
    admin_cleanup_service_account_email = module.gcp_prod_environment[0].admin_cleanup_service_account_email
    readonly_service_account_email      = module.gcp_prod_environment[0].readonly_service_account_email
  } : null
  sensitive = true
}

output "gcp_dev_environment" {
  description = "Admin cleanup and readonly service account details for the dev environment"
  value = var.enable_gcp_dev_environment ? {
    deployer_email                      = module.gcp_dev_environment[0].deployer_email
    admin_cleanup_service_account_email = module.gcp_dev_environment[0].admin_cleanup_service_account_email
    readonly_service_account_email      = module.gcp_dev_environment[0].readonly_service_account_email
  } : null
  sensitive = true
}

output "gcp_ops_environment" {
  description = "Admin cleanup and readonly service account details for the ops environment"
  value = var.enable_gcp_ops_environment ? {
    deployer_email                      = module.gcp_ops_environment[0].deployer_email
    admin_cleanup_service_account_email = module.gcp_ops_environment[0].admin_cleanup_service_account_email
    readonly_service_account_email      = module.gcp_ops_environment[0].readonly_service_account_email
  } : null
  sensitive = true
}

##############################################################################
# GCP SCENARIO OUTPUTS
##############################################################################

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate" {
  description = "All outputs for gcp-cloudrunservicefunctions-001-iam-serviceaccountsactas+cloudfunctions-functionscreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].target_sa_id
    build_sa_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].build_sa_email
    build_sa_id       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].build_sa_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].region
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate" {
  description = "All outputs for gcp-cloudrunservicefunctions-002-cloudfunctions-functionsupdate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate ? {
    starting_sa_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].starting_sa_email
    starting_sa_id       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].starting_sa_id
    deployer_email       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].deployer_email
    target_sa_email      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].target_sa_email
    target_sa_id         = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].target_sa_id
    build_sa_email       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].build_sa_email
    build_sa_id          = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].build_sa_id
    region               = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].region
    victim_function_name = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].victim_function_name
    attack_path          = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].attack_path
    flag_secret_id       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].flag_secret_id
    flag_secret_name     = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate" {
  description = "All outputs for gcp-cloudfunctionsv1-001-iam-serviceaccountsactas+cloudfunctions-functionscreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].target_sa_id
    build_sa_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].build_sa_email
    build_sa_id       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].build_sa_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].region
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate" {
  description = "All outputs for gcp-cloudfunctionsv1-002-cloudfunctions-functionsupdate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate ? {
    starting_sa_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].starting_sa_email
    starting_sa_id       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].starting_sa_id
    deployer_email       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].deployer_email
    target_sa_email      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].target_sa_email
    target_sa_id         = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].target_sa_id
    build_sa_email       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].build_sa_email
    build_sa_id          = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].build_sa_id
    region               = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].region
    victim_function_name = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].victim_function_name
    attack_path          = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].attack_path
    flag_secret_id       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].flag_secret_id
    flag_secret_name     = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate" {
  description = "All outputs for gcp-cloudrunserviceimages-001-iam-serviceaccountsactas+run-servicescreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].target_sa_id
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].region
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate" {
  description = "All outputs for gcp-cloudrunserviceimages-002-iam-serviceaccountsactas+run-servicesupdate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate ? {
    starting_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].starting_sa_email
    starting_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].starting_sa_id
    deployer_email      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].deployer_email
    target_sa_email     = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].target_sa_email
    target_sa_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].target_sa_id
    victim_service_name = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].victim_service_name
    project_id          = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].project_id
    region              = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].region
    attack_path         = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].attack_path
    flag_secret_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].flag_secret_id
    flag_secret_name    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken" {
  description = "All outputs for gcp-iam-001-iam-serviceaccountsgetaccesstoken one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken[0].target_sa_id
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy" {
  description = "All outputs for gcp-iam-002-iam-serviceaccountssetiampolicy one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy[0].target_sa_id
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate" {
  description = "All outputs for gcp-cloudbuild-001-iam-serviceaccountsactas+cloudbuild-buildscreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].target_sa_id
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].region
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate" {
  description = "All outputs for gcp-cloudscheduler-001-iam-serviceaccountsactas+cloudscheduler-jobscreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].target_sa_id
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].region
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate" {
  description = "All outputs for gcp-cloudscheduler-002-iam-serviceaccountsactas+cloudscheduler-jobsupdate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].target_sa_id
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].region
    victim_job_name   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].victim_job_name
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate" {
  description = "All outputs for gcp-iam-003-iam-rolesupdate self-escalation to-admin scenario"
  value = var.enable_gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate ? {
    starting_sa_email = module.gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate[0].deployer_email
    editable_role_id  = module.gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate[0].editable_role_id
    attack_path       = module.gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate" {
  description = "All outputs for gcp-cloudtasks-001-iam-serviceaccountsactas+cloudtasks-queuescreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].target_sa_id
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].region
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate" {
  description = "All outputs for gcp-compute-001-iam-serviceaccountsactas+compute-instancescreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].target_sa_id
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].region
    zone              = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].zone
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset" {
  description = "All outputs for gcp-compute-002-iam-serviceaccountsactas+compute-instancesreset one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].target_sa_id
    target_vm_name    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].target_vm_name
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].region
    zone              = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].zone
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart" {
  description = "All outputs for gcp-compute-003-iam-serviceaccountsactas+compute-instancesstart one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].target_sa_id
    target_vm_name    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].target_vm_name
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].region
    zone              = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].zone
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate" {
  description = "All outputs for gcp-cloudtasks-002-iam-serviceaccountsactas+cloudtasks-taskscreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].target_sa_id
    queue_name        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].queue_name
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].region
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate[0].flag_secret_name
  } : null
  sensitive = true
}

output "gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate" {
  description = "All outputs for gcp-inframanager-001-iam-serviceaccountsactas+config-deploymentscreate one-hop to-admin scenario"
  value = var.enable_gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate ? {
    starting_sa_email = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].starting_sa_email
    starting_sa_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].starting_sa_id
    deployer_email    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].deployer_email
    target_sa_email   = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].target_sa_email
    target_sa_id      = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].target_sa_id
    project_id        = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].project_id
    region            = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].region
    attack_path       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].attack_path
    flag_secret_id    = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].flag_secret_id
    flag_secret_name  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].flag_secret_name
    source_bucket     = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].source_bucket
    artifacts_bucket  = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].artifacts_bucket
    im_location       = module.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate[0].im_location
  } : null
  sensitive = true
}
