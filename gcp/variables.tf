variable "gcp_region" {
  description = "GCP region to deploy resources into"
  type        = string
  default     = "us-central1"
}

variable "prod_project_id" {
  description = "GCP project ID for the prod environment"
  type        = string
}

variable "dev_project_id" {
  description = "GCP project ID for the dev environment (optional — falls back to prod project)"
  type        = string
  default     = ""
}

variable "operations_project_id" {
  description = "GCP project ID for the operations environment (optional — falls back to prod project)"
  type        = string
  default     = ""
}

##############################################################################
# ENVIRONMENT ENABLEMENT FLAGS
##############################################################################

variable "enable_gcp_prod_environment" {
  description = "Enable the prod environment (admin cleanup + readonly service accounts)"
  type        = bool
  default     = true
}

variable "enable_gcp_dev_environment" {
  description = "Enable the dev environment (for cross-account scenarios)"
  type        = bool
  default     = false
}

variable "enable_gcp_ops_environment" {
  description = "Enable the ops environment (for cross-account scenarios)"
  type        = bool
  default     = false
}

variable "scenario_flags" {
  description = "Map of scenario ID to CTF flag value, used by scenarios that support flag capture"
  type        = map(string)
  default     = {}
}

##############################################################################
# GCP SCENARIO ENABLEMENT FLAGS
##############################################################################
# Added here as GCP contributions land, following the same
# enable_single_account_privesc_{category}_to_{target}_{path_id} convention
# used by the AWS root's variables.tf.

# SINGLE-ACCOUNT PRIVESC ONE-HOP TO-ADMIN

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_001_iam_serviceaccountsactas_cloudfunctions_functionscreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudrunservicefunctions-001-iam-serviceaccountsactas+cloudfunctions-functionscreate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunservicefunctions_002_cloudfunctions_functionsupdate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudrunservicefunctions-002-cloudfunctions-functionsupdate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_001_iam_serviceaccountsactas_cloudfunctions_functionscreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudfunctionsv1-001-iam-serviceaccountsactas+cloudfunctions-functionscreate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudfunctionsv1_002_cloudfunctions_functionsupdate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudfunctionsv1-002-cloudfunctions-functionsupdate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudrunserviceimages-001-iam-serviceaccountsactas+run-servicescreate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudrunserviceimages-002-iam-serviceaccountsactas+run-servicesupdate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_iam_001_iam_serviceaccountsgetaccesstoken" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-iam-001-iam-serviceaccountsgetaccesstoken"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_iam_002_iam_serviceaccountssetiampolicy" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-iam-002-iam-serviceaccountssetiampolicy"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudbuild-001-iam-serviceaccountsactas+cloudbuild-buildscreate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_001_iam_serviceaccountsactas_cloudscheduler_jobscreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudscheduler-001-iam-serviceaccountsactas+cloudscheduler-jobscreate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudscheduler-002-iam-serviceaccountsactas+cloudscheduler-jobsupdate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudtasks-001-iam-serviceaccountsactas+cloudtasks-queuescreate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_001_iam_serviceaccountsactas_compute_instancescreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-compute-001-iam-serviceaccountsactas+compute-instancescreate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_002_iam_serviceaccountsactas_compute_instancesreset" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-compute-002-iam-serviceaccountsactas+compute-instancesreset"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-compute-003-iam-serviceaccountsactas+compute-instancesstart"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-cloudtasks-002-iam-serviceaccountsactas+cloudtasks-taskscreate"
  type        = bool
  default     = false
}

variable "enable_gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate" {
  description = "Enable: gcp single-account → privesc-one-hop → to-admin → gcp-inframanager-001-iam-serviceaccountsactas+config-deploymentscreate"
  type        = bool
  default     = false
}

# SINGLE-ACCOUNT PRIVESC SELF-ESCALATION TO-ADMIN

variable "enable_gcp_single_account_privesc_self_escalation_to_admin_gcp_iam_003_iam_rolesupdate" {
  description = "Enable: gcp single-account → privesc-self-escalation → to-admin → gcp-iam-003-iam-rolesupdate"
  type        = bool
  default     = false
}
