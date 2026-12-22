# Outputs for pathfinding starting users
output "dev_pathfinding_starting_user_access_key_id" {
  description = "Access key ID for the pathfinding starting user in dev environment"
  value       = var.enable_dev_environment ? module.dev_environment[0].pathfinding_starting_user_access_key_id : null
  sensitive   = true
}

output "dev_pathfinding_starting_user_secret_access_key" {
  description = "Secret access key for the pathfinding starting user in dev environment"
  value       = var.enable_dev_environment ? module.dev_environment[0].pathfinding_starting_user_secret_access_key : null
  sensitive   = true
}


output "operations_pathfinding_starting_user_access_key_id" {
  description = "Access key ID for the pathfinding starting user in operations environment"
  value       = var.enable_ops_environment ? module.ops_environment[0].pathfinding_starting_user_access_key_id : null
  sensitive   = true
}

output "operations_pathfinding_starting_user_secret_access_key" {
  description = "Secret access key for the pathfinding starting user in operations environment"
  value       = var.enable_ops_environment ? module.ops_environment[0].pathfinding_starting_user_secret_access_key : null
  sensitive   = true
}

# Resource suffix for globally unique resources
output "resource_suffix" {
  description = "Random suffix used for globally unique resources"
  value       = random_string.resource_suffix.result
}

# Admin cleanup user outputs
output "dev_admin_user_for_cleanup_access_key_id" {
  description = "Access key ID for the admin cleanup user in dev environment"
  value       = var.enable_dev_environment ? module.dev_environment[0].admin_user_for_cleanup_access_key_id : null
  sensitive   = true
}

output "dev_admin_user_for_cleanup_secret_access_key" {
  description = "Secret access key for the admin cleanup user in dev environment"
  value       = var.enable_dev_environment ? module.dev_environment[0].admin_user_for_cleanup_secret_access_key : null
  sensitive   = true
}

output "prod_admin_user_for_cleanup_access_key_id" {
  description = "Access key ID for the admin cleanup user in prod environment"
  value       = var.enable_prod_environment ? module.prod_environment[0].admin_user_for_cleanup_access_key_id : null
  sensitive   = true
}

output "prod_admin_user_for_cleanup_secret_access_key" {
  description = "Secret access key for the admin cleanup user in prod environment"
  value       = var.enable_prod_environment ? module.prod_environment[0].admin_user_for_cleanup_secret_access_key : null
  sensitive   = true
}

output "operations_admin_user_for_cleanup_access_key_id" {
  description = "Access key ID for the admin cleanup user in operations environment"
  value       = var.enable_ops_environment ? module.ops_environment[0].admin_user_for_cleanup_access_key_id : null
  sensitive   = true
}

output "operations_admin_user_for_cleanup_secret_access_key" {
  description = "Secret access key for the admin cleanup user in operations environment"
  value       = var.enable_ops_environment ? module.ops_environment[0].admin_user_for_cleanup_secret_access_key : null
  sensitive   = true
}

# ReadOnly user outputs
output "prod_readonly_user_access_key_id" {
  description = "Access key ID for the readonly user in prod environment"
  value       = var.enable_prod_environment ? module.prod_environment[0].readonly_user_access_key_id : null
  sensitive   = true
}

output "prod_readonly_user_secret_access_key" {
  description = "Secret access key for the readonly user in prod environment"
  value       = var.enable_prod_environment ? module.prod_environment[0].readonly_user_secret_access_key : null
  sensitive   = true
}

output "dev_readonly_user_access_key_id" {
  description = "Access key ID for the readonly user in dev environment"
  value       = var.enable_dev_environment ? module.dev_environment[0].readonly_user_access_key_id : null
  sensitive   = true
}

output "dev_readonly_user_secret_access_key" {
  description = "Secret access key for the readonly user in dev environment"
  value       = var.enable_dev_environment ? module.dev_environment[0].readonly_user_secret_access_key : null
  sensitive   = true
}

output "operations_readonly_user_access_key_id" {
  description = "Access key ID for the readonly user in operations environment"
  value       = var.enable_ops_environment ? module.ops_environment[0].readonly_user_access_key_id : null
  sensitive   = true
}

output "operations_readonly_user_secret_access_key" {
  description = "Secret access key for the readonly user in operations environment"
  value       = var.enable_ops_environment ? module.ops_environment[0].readonly_user_secret_access_key : null
  sensitive   = true
}

##############################################################################
# CONDITIONAL SCENARIO OUTPUTS
# Only output if the scenario is enabled
##############################################################################


output "prod_multi_hop_to_bucket_role_chain_s3_bucket_name" {
  description = "Name of the S3 bucket in prod multi-hop role-chain-to-s3 scenario"
  value       = var.enable_single_account_privesc_multi_hop_to_bucket_role_chain_to_s3 ? module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].s3_bucket_name : null
}

output "prod_account_id" {
  description = "ID of the prod account (derived from AWS profile)"
  value       = local.prod_account_id
}

output "dev_account_id" {
  description = "ID of the dev account (derived from AWS profile)"
  value       = local.dev_account_id
}

output "operations_account_id" {
  description = "ID of the operations account (derived from AWS profile)"
  value       = local.operations_account_id
}

output "attacker_account_id" {
  description = "ID of the attacker account (derived from AWS profile)"
  value       = local.attacker_account_id
}

output "attacker_admin_user_access_key_id" {
  description = "Access key ID for the attacker admin user"
  value       = var.enable_attacker_environment ? module.attacker_environment[0].admin_user_access_key_id : null
  sensitive   = true
}

output "attacker_admin_user_secret_access_key" {
  description = "Secret access key for the attacker admin user"
  value       = var.enable_attacker_environment ? module.attacker_environment[0].admin_user_secret_access_key : null
  sensitive   = true
}

output "aws_region" {
  description = "AWS region for resources"
  value       = var.aws_region
}

##############################################################################
# GROUPED SCENARIO OUTPUTS (for demo scripts)
# These group all related outputs for a scenario into a single object
##############################################################################

# Self-escalation to-admin scenarios
output "single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy" {
  description = "All outputs for iam-008-iam-attachuserpolicy self-escalation scenario"
  value = var.enable_single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy ? {
    starting_user_name              = module.single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy[0].starting_user_secret_access_key
    attack_path                     = module.single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_self_escalation_to_admin_iam_008_iam_attachuserpolicy[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

output "single_account_privesc_self_escalation_to_admin_iam_007_iam_putuserpolicy" {
  description = "All outputs for iam-007-iam-putuserpolicy self-escalation scenario"
  value = var.enable_single_account_privesc_self_escalation_to_admin_iam_007_iam_putuserpolicy ? {
    starting_user_name              = module.single_account_privesc_self_escalation_to_admin_iam_007_iam_putuserpolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_self_escalation_to_admin_iam_007_iam_putuserpolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_admin_iam_007_iam_putuserpolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_admin_iam_007_iam_putuserpolicy[0].starting_user_secret_access_key
    attack_path                     = module.single_account_privesc_self_escalation_to_admin_iam_007_iam_putuserpolicy[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy" {
  description = "All outputs for iam-005-iam-putrolepolicy self-escalation scenario"
  value = var.enable_single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy ? {
    starting_user_name              = module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0].starting_user_secret_access_key
    starting_role_arn               = module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0].starting_role_arn
    starting_role_name              = module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0].starting_role_name
    policy_arn                      = module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0].policy_arn
    attack_path                     = module.single_account_privesc_self_escalation_to_admin_iam_005_iam_putrolepolicy[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy" {
  description = "All outputs for iam-009-iam-attachrolepolicy self-escalation scenario"
  value = var.enable_single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy ? {
    starting_user_name              = module.single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy[0].starting_user_secret_access_key
    starting_role_arn               = module.single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy[0].starting_role_arn
    starting_role_name              = module.single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy[0].starting_role_name
    policy_arn                      = module.single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy[0].policy_arn
    attack_path                     = module.single_account_privesc_self_escalation_to_admin_iam_009_iam_attachrolepolicy[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion" {
  description = "All outputs for iam-001-iam-createpolicyversion self-escalation scenario"
  value = var.enable_single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion ? {
    starting_user_name              = module.single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion[0].starting_user_secret_access_key
    starting_role_arn               = module.single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion[0].starting_role_arn
    starting_role_name              = module.single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion[0].starting_role_name
    policy_arn                      = module.single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion[0].policy_arn
    attack_path                     = module.single_account_privesc_self_escalation_to_admin_iam_001_iam_createpolicyversion[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup" {
  description = "All outputs for iam-013-iam-addusertogroup self-escalation scenario"
  value = var.enable_single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup ? {
    start_user_name              = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].start_user_name
    start_user_arn               = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].start_user_arn
    start_user_access_key_id         = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].start_user_access_key_id
    start_user_secret_access_key     = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].start_user_secret_access_key
    starting_user_access_key_id      = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].starting_user_access_key_id
    starting_user_secret_access_key  = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].starting_user_secret_access_key
    admin_group_name                 = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].admin_group_name
    admin_group_arn                  = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].admin_group_arn
    attack_path                      = module.single_account_privesc_self_escalation_to_admin_iam_013_iam_addusertogroup[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy" {
  description = "All outputs for iam-010-iam-attachgrouppolicy self-escalation scenario"
  value = var.enable_single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy ? {
    starting_user_name              = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].starting_user_secret_access_key
    group_name                      = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].group_name
    group_arn                       = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].group_arn
    attack_path                     = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_self_escalation_to_admin_iam_010_iam_attachgrouppolicy[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

output "single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy" {
  description = "All outputs for iam-011-iam-putgrouppolicy self-escalation scenario"
  value = var.enable_single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy ? {
    privesc_user_name              = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].privesc_user_name
    privesc_user_arn               = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].privesc_user_arn
    privesc_user_access_key_id      = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].privesc_user_access_key_id
    privesc_user_secret_access_key  = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].privesc_user_secret_access_key
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].starting_user_secret_access_key
    target_group_name              = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].target_group_name
    target_group_arn               = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].target_group_arn
    attack_path                    = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].attack_path
    flag_ssm_parameter_name        = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn         = module.single_account_privesc_self_escalation_to_admin_iam_011_iam_putgrouppolicy[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

# One-hop to-admin scenarios
output "single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy" {
  description = "All outputs for iam-019-iam-attachrolepolicy+iam-updateassumerolepolicy one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_019_iam_attachrolepolicy_iam_updateassumerolepolicy[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole" {
  description = "All outputs for iam-014-iam-attachrolepolicy+sts-assumerole one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].target_role_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_014_iam_attachrolepolicy_sts_assumerole[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey" {
  description = "All outputs for iam-015-iam-attachuserpolicy+iam-createaccesskey one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey[0].starting_user_secret_access_key
    target_user_name                = module.single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey[0].target_user_name
    target_user_arn                 = module.single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey[0].target_user_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_015_iam_attachuserpolicy_iam_createaccesskey[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice" {
  description = "All outputs for apprunner-002-apprunner-updateservice one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].starting_user_secret_access_key
    target_service_name             = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].target_service_name
    target_service_arn              = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].target_service_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_apprunner_002_apprunner_updateservice[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy" {
  description = "All outputs for iam-012-iam-updateassumerolepolicy one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy[0].target_role_name
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_012_iam_updateassumerolepolicy[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile" {
  description = "All outputs for iam-004-iam-createloginprofile one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].starting_user_secret_access_key
    starting_role_arn               = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].starting_role_arn
    starting_role_name              = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].starting_role_name
    admin_user_arn                  = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].admin_user_arn
    admin_user_name                 = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].admin_user_name
    admin_access_key_id             = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].admin_access_key_id
    admin_secret_access_key         = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].admin_secret_access_key
    console_login_url               = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].console_login_url
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_iam_004_iam_createloginprofile[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy" {
  description = "All outputs for iam-020-iam-createpolicyversion+iam-updateassumerolepolicy one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].target_role_arn
    target_policy_name              = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].target_policy_name
    target_policy_arn               = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].target_policy_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_iam_020_iam_createpolicyversion_iam_updateassumerolepolicy[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole" {
  description = "All outputs for iam-016-iam-createpolicyversion+sts-assumerole one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].target_role_arn
    target_policy_name              = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].target_policy_name
    target_policy_arn               = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].target_policy_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_016_iam_createpolicyversion_sts_assumerole[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile" {
  description = "All outputs for iam-006-iam-updateloginprofile one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].starting_user_secret_access_key
    admin_user_arn                  = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].admin_user_arn
    admin_user_name                 = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].admin_user_name
    original_password               = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].original_password
    console_login_url               = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].console_login_url
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_006_iam_updateloginprofile[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole" {
  description = "All outputs for sts-001-sts-assumerole one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].admin_role_name
    attack_path                     = module.single_account_privesc_one_hop_to_admin_sts_001_sts_assumerole[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey" {
  description = "All outputs for iam-002-iam-createaccesskey one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].starting_user_secret_access_key
    admin_user_name                 = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].admin_user_name
    admin_user_arn                  = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].admin_user_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_002_iam_createaccesskey[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey" {
  description = "All outputs for iam-003-iam-deleteaccesskey+createaccesskey one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].starting_user_secret_access_key
    admin_user_name                 = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].admin_user_name
    admin_user_arn                  = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].admin_user_arn
    admin_user_existing_key_1_id    = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].admin_user_existing_key_1_id
    admin_user_existing_key_2_id    = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].admin_user_existing_key_2_id
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_003_iam_deleteaccesskey_createaccesskey[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob" {
  description = "All outputs for amplify-001-iam-passrole+amplify-createapp+amplify-createbranch+amplify-startjob one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].admin_role_name
    codecommit_repo_name            = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].codecommit_repo_name
    codecommit_repo_arn             = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].codecommit_repo_arn
    codecommit_repo_clone_url_http  = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].codecommit_repo_clone_url_http
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_amplify_001_iam_passrole_amplify_createapp_amplify_createbranch_amplify_startjob[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice" {
  description = "All outputs for apprunner-001-iam-passrole+apprunner-createservice one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_apprunner_001_iam_passrole_apprunner_createservice[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter" {
  description = "All outputs for iam-passrole+bedrockagentcore-codeinterpreter one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_bedrock_001_iam_passrole_bedrockagentcore_codeinterpreter[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke" {
  description = "All outputs for bedrock-002-bedrockagentcore-startsession+invoke one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].target_role_arn
    existing_interpreter_id         = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].existing_interpreter_id
    existing_interpreter_arn        = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].existing_interpreter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_bedrock_002_bedrockagentcore_startsession_invoke[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime" {
  description = "All outputs for bedrock-003-iam-passrole+bedrockagentcore-createagentruntime one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].target_role_arn
    attacker_ecr_image_uri          = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].attacker_ecr_image_uri
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].attack_path
    attacker_account_aws_profile    = module.single_account_privesc_one_hop_to_admin_bedrock_003_iam_passrole_bedrockagentcore_createagentruntime[0].attacker_account_aws_profile
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand" {
  description = "All outputs for bedrock-004-bedrockagentcore-invokeagentcommand one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].target_role_name
    target_runtime_arn              = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].target_runtime_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_bedrock_004_bedrockagentcore_invokeagentcommand[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness" {
  description = "All outputs for bedrock-005-iam-passrole+bedrockagentcore-createharness one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].target_role_name
    bedrock_model_id                = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].bedrock_model_id
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_bedrock_005_iam_passrole_bedrockagentcore_createharness[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser" {
  description = "All outputs for bedrock-006-iam-passrole+bedrockagentcore-createbrowser one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].target_role_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_bedrock_006_iam_passrole_bedrockagentcore_createbrowser[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp" {
  description = "All outputs for bedrock-007-bedrockagentcore-startbrowsersession+cdp one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].target_role_name
    target_browser_ssm_param        = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].target_browser_ssm_param
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_bedrock_007_bedrockagentcore_startbrowsersession_cdp[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell" {
  description = "All outputs for bedrock-008-bedrockagentcore-invokeagentcommandshell one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].target_role_name
    target_runtime_arn              = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].target_runtime_arn
    target_runtime_name             = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].target_runtime_name
    ecr_repository_url              = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].ecr_repository_url
    ecr_image_uri                   = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].ecr_image_uri
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_bedrock_008_bedrockagentcore_invokeagentcommandshell[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles" {
  description = "All outputs for cognito-identity-001 one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles[0].admin_role_arn
    identity_pool_id                = module.single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles[0].identity_pool_id
    attack_path                     = module.single_account_privesc_one_hop_to_admin_cognito_identity_001_iam_passrole_cognito_identity_setidentitypoolroles[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances" {
  description = "All outputs for ec2-001-iam-passrole+ec2-runinstances one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].admin_role_name
    instance_profile_arn            = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].instance_profile_arn
    instance_profile_name           = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].instance_profile_name
    security_group_id               = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].security_group_id
    default_subnet_id               = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].default_subnet_id
    ami_id                          = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].ami_id
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ec2_001_iam_passrole_ec2_runinstances[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances" {
  description = "All outputs for ec2-003-iam-passrole+ec2-requestspotinstances one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].admin_role_name
    instance_profile_arn            = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].instance_profile_arn
    instance_profile_name           = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].instance_profile_name
    security_group_id               = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].security_group_id
    default_subnet_id               = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].default_subnet_id
    ami_id                          = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].ami_id
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_ec2_003_iam_passrole_ec2_requestspotinstances[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate" {
  description = "All outputs for ec2-005 → ec2-createlaunchtemplateversion+ec2-modifylaunchtemplate one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate ? {
    starting_user_name                    = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].starting_user_name
    starting_user_arn                     = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].starting_user_arn
    starting_user_access_key_id           = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].starting_user_access_key_id
    starting_user_secret_access_key       = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].starting_user_secret_access_key
    lowpriv_role_arn                      = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].lowpriv_role_arn
    lowpriv_role_name                     = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].lowpriv_role_name
    lowpriv_instance_profile_arn          = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].lowpriv_instance_profile_arn
    target_admin_role_arn                 = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].target_admin_role_arn
    target_admin_role_name                = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].target_admin_role_name
    target_admin_instance_profile_arn     = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].target_admin_instance_profile_arn
    target_admin_instance_profile_name    = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].target_admin_instance_profile_name
    victim_launch_template_id             = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].victim_launch_template_id
    victim_launch_template_name           = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].victim_launch_template_name
    victim_launch_template_latest_version = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].victim_launch_template_latest_version
    victim_asg_name                       = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].victim_asg_name
    victim_security_group_id              = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].victim_security_group_id
    attack_path                           = module.single_account_privesc_one_hop_to_admin_ec2_005_ec2_createlaunchtemplateversion_ec2_modifylaunchtemplate[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask" {
  description = "All outputs for ecs-002-iam-passrole+ecs-createcluster+ecs-registertaskdefinition+ecs-runtask one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].target_role_name
    account_id                      = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].account_id
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ecs_002_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_runtask[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask" {
  description = "All outputs for iam-passrole+ecs-registertaskdefinition+ecs-runtask one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].target_role_name
    ecs_cluster_name                = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].ecs_cluster_name
    ecs_cluster_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].ecs_cluster_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_ecs_004_iam_passrole_ecs_registertaskdefinition_ecs_runtask[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask" {
  description = "All outputs for ecs-005-iam-passrole+ecs-registertaskdefinition+ecs-starttask one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].target_role_name
    ecs_cluster_name                = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].ecs_cluster_name
    ecs_cluster_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].ecs_cluster_arn
    container_instance_id           = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].container_instance_id
    container_instance_arn          = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].container_instance_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ecs_005_iam_passrole_ecs_registertaskdefinition_ecs_starttask[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice" {
  description = "All outputs for ecs-003-iam-passrole+ecs-registertaskdefinition+ecs-createservice one-hop to-admin scenario [Path ID: ecs-003]"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].target_role_name
    ecs_cluster_name                = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].ecs_cluster_name
    ecs_cluster_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].ecs_cluster_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ecs_003_iam_passrole_ecs_registertaskdefinition_ecs_createservice[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice" {
  description = "All outputs for ecs-001-iam-passrole+ecs-createcluster+ecs-registertaskdefinition+ecs-createservice one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice[0].target_role_name
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ecs_001_iam_passrole_ecs_createcluster_ecs_registertaskdefinition_ecs_createservice[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks" {
  description = "All outputs for ecs-006-ecs-executecommand+describetasks one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].target_role_arn
    ecs_cluster_name                = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].ecs_cluster_name
    ecs_cluster_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].ecs_cluster_arn
    ecs_service_name                = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].ecs_service_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ecs_006_ecs_executecommand_describetasks[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance" {
  description = "All outputs for ecs-007-iam-passrole+ecs-starttask+ecs-registercontainerinstance one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance ? {
    starting_principal_arn       = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].starting_principal_arn
    starting_principal_name      = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].starting_principal_name
    target_role_arn              = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].target_role_arn
    target_role_name             = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].target_role_name
    cluster_name                 = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].cluster_name
    cluster_arn                  = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].cluster_arn
    existing_task_definition_arn = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].existing_task_definition_arn
    container_instance_id        = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].container_instance_id
    attack_path                  = module.single_account_privesc_one_hop_to_admin_ecs_007_iam_passrole_ecs_starttask_ecs_registercontainerinstance[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask" {
  description = "All outputs for ecs-008-iam-passrole+ecs-runtask one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].target_role_name
    cluster_name                    = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].cluster_name
    cluster_arn                     = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].cluster_arn
    existing_task_definition_arn    = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].existing_task_definition_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_ecs_008_iam_passrole_ecs_runtask[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask" {
  description = "All outputs for ecs-009-iam-passrole+ecs-starttask one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].target_role_name
    cluster_name                    = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].cluster_name
    cluster_arn                     = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].cluster_arn
    existing_task_definition_arn    = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].existing_task_definition_arn
    container_instance_id           = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].container_instance_id
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_ecs_009_iam_passrole_ecs_starttask[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint" {
  description = "All outputs for glue-001-iam-passrole+glue-createdevendpoint one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_glue_001_iam_passrole_glue_createdevendpoint[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint" {
  description = "All outputs for glue-002-glue-updatedevendpoint one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].target_role_arn
    dev_endpoint_name               = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].dev_endpoint_name
    dev_endpoint_arn                = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].dev_endpoint_arn
    dev_endpoint_address            = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].dev_endpoint_address
    attack_path                     = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_glue_002_glue_updatedevendpoint[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger" {
  description = "All outputs for iam-passrole+glue-createjob+glue-createtrigger one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].target_role_arn
    script_bucket_name              = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].script_bucket_name
    script_s3_path                  = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].script_s3_path
    attack_path                     = module.single_account_privesc_one_hop_to_admin_glue_004_iam_passrole_glue_createjob_glue_createtrigger[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun" {
  description = "All outputs for iam-passrole+glue-createjob+glue-startjobrun one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].target_role_arn
    script_bucket_name              = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].script_bucket_name
    script_s3_path                  = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].script_s3_path
    attack_path                     = module.single_account_privesc_one_hop_to_admin_glue_003_iam_passrole_glue_createjob_glue_startjobrun[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun" {
  description = "All outputs for iam-passrole+glue-updatejob+glue-startjobrun one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].target_role_arn
    initial_role_name               = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].initial_role_name
    initial_role_arn                = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].initial_role_arn
    glue_job_name                   = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].glue_job_name
    script_bucket_name              = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].script_bucket_name
    benign_script_s3_path           = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].benign_script_s3_path
    malicious_script_s3_path        = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].malicious_script_s3_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_glue_005_iam_passrole_glue_updatejob_glue_startjobrun[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger" {
  description = "All outputs for glue-006-iam-passrole+glue-updatejob+glue-createtrigger one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].target_role_arn
    initial_role_name               = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].initial_role_name
    initial_role_arn                = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].initial_role_arn
    glue_job_name                   = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].glue_job_name
    script_bucket_name              = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].script_bucket_name
    benign_script_s3_path           = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].benign_script_s3_path
    malicious_script_s3_path        = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].malicious_script_s3_path
    attack_path                     = module.single_account_privesc_one_hop_to_admin_glue_006_iam_passrole_glue_updatejob_glue_createtrigger[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement" {
  description = "All outputs for glue-007-iam-passrole+glue-createsession+glue-runstatement one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].starting_user_secret_access_key
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].admin_role_name
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].admin_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_glue_007_iam_passrole_glue_createsession_glue_runstatement[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission" {
  description = "All outputs for lambda-006-iam-passrole+lambda-createfunction+lambda-addpermission one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].target_role_name
    attack_path                     = module.single_account_privesc_one_hop_to_admin_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction" {
  description = "All outputs for lambda-001-iam-passrole+lambda-createfunction+lambda-invokefunction one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].target_role_name
    attack_path                     = module.single_account_privesc_one_hop_to_admin_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].attack_path
  } : null
  sensitive = true
}

# Self-escalation to-bucket scenarios
output "single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy" {
  description = "All outputs for iam-005 (iam-putrolepolicy) self-escalation to-bucket scenario"
  value = var.enable_single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy ? {
    starting_user_name              = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].starting_user_secret_access_key
    starting_role_arn               = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].starting_role_arn
    starting_role_name              = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].starting_role_name
    target_role_arn                 = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].target_role_arn
    target_role_name                = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].target_role_name
    bucket_name                     = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].bucket_name
    bucket_arn                      = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].bucket_arn
    attack_path                     = module.single_account_privesc_self_escalation_to_bucket_iam_005_iam_putrolepolicy[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy" {
  description = "All outputs for iam-009-iam-attachrolepolicy self-escalation to-bucket scenario"
  value = var.enable_single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy ? {
    starting_user_name              = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].starting_user_secret_access_key
    starting_role_arn               = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].starting_role_arn
    starting_role_name              = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].starting_role_name
    bucket_name                     = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].bucket_name
    bucket_arn                      = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].bucket_arn
    bucket_access_policy_arn        = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].bucket_access_policy_arn
    attack_path                     = module.single_account_privesc_self_escalation_to_bucket_iam_009_iam_attachrolepolicy[0].attack_path
  } : null
  sensitive = true
}

# One-hop to-bucket scenarios
output "single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy" {
  description = "All outputs for iam-012-iam-updateassumerolepolicy one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].starting_user_secret_access_key
    starting_role_arn               = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].starting_role_arn
    starting_role_name              = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].starting_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].target_role_name
    bucket_name                     = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].bucket_name
    bucket_arn                      = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].bucket_arn
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_iam_012_iam_updateassumerolepolicy[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset" {
  description = "All outputs for cloudformation-005-cloudformation-createchangeset+executechangeset one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].starting_user_secret_access_key
    stack_name                      = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].stack_name
    stack_role_arn                  = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].stack_role_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_cloudformation_005_cloudformation_createchangeset_executechangeset[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack" {
  description = "All outputs for cloudformation-002-cloudformation-updatestack one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack[0].starting_user_secret_access_key
    stack_name                      = module.single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack[0].stack_name
    stack_role_arn                  = module.single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack[0].stack_role_arn
    escalated_role_name             = module.single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack[0].escalated_role_name
    attack_path                     = module.single_account_privesc_one_hop_to_admin_cloudformation_002_cloudformation_updatestack[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset" {
  description = "All outputs for cloudformation-004-iam-passrole+cloudformation-updatestackset one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].starting_user_secret_access_key
    stackset_name                   = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].stackset_name
    stackset_id                     = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].stackset_id
    execution_role_name             = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].execution_role_name
    execution_role_arn              = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].execution_role_arn
    administration_role_name        = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].administration_role_name
    administration_role_arn         = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].administration_role_arn
    escalated_role_name             = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].escalated_role_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_cloudformation_004_iam_passrole_cloudformation_updatestackset[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation" {
  description = "All outputs for cloudformation-001-iam-passrole-cloudformation one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation[0].admin_role_name
    escalated_role_name             = module.single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation[0].escalated_role_name
    attack_path                     = module.single_account_privesc_one_hop_to_admin_cloudformation_001_iam_passrole_cloudformation[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances" {
  description = "All outputs for cloudformation-003-iam-passrole+cloudformation-createstackset+cloudformation-createstackinstances one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].starting_user_secret_access_key
    execution_role_arn              = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].execution_role_arn
    execution_role_name             = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].execution_role_name
    administration_role_arn         = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].administration_role_arn
    administration_role_name        = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].administration_role_name
    escalated_role_name             = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].escalated_role_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_cloudformation_003_iam_passrole_cloudformation_createstackset_cloudformation_createstackinstances[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild" {
  description = "All outputs for codebuild-001-iam-passrole+codebuild-createproject+codebuild-startbuild one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].target_role_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_codebuild_001_iam_passrole_codebuild_createproject_codebuild_startbuild[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob" {
  description = "All outputs for batch-001-iam-passrole+batch-registerjobdefinition+batch-submitjob one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].admin_role_name
    execution_role_arn              = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].execution_role_arn
    job_queue_arn                   = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].job_queue_arn
    job_queue_name                  = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].job_queue_name
    compute_environment_arn         = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].compute_environment_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_batch_001_iam_passrole_batch_registerjobdefinition_batch_submitjob[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob" {
  description = "All outputs for batch-002-batch-submitjob one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].admin_role_name
    job_definition_name             = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].job_definition_name
    job_definition_arn              = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].job_definition_arn
    job_queue_name                  = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].job_queue_name
    job_queue_arn                   = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].job_queue_arn
    compute_environment_arn         = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].compute_environment_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_batch_002_batch_submitjob[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob" {
  description = "All outputs for batch-003-iam-passrole+batch-createcomputeenvironment+batch-createjobqueue+batch-registerjobdefinition+batch-submitjob one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].admin_role_name
    execution_role_arn              = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].execution_role_arn
    security_group_id               = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].security_group_id
    subnet_id                       = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].subnet_id
    vpc_id                          = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].vpc_id
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_batch_003_iam_passrole_batch_createcomputeenvironment_batch_createjobqueue_batch_registerjobdefinition_batch_submitjob[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob" {
  description = "All outputs for braket-001-iam-passrole+braket-createjob one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].admin_role_name
    s3_bucket_name                  = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].s3_bucket_name
    s3_bucket_arn                   = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].s3_bucket_arn
    attacker_bucket_name            = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].attacker_bucket_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_braket_001_iam_passrole_braket_createjob[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch" {
  description = "All outputs for codebuild-004-iam-passrole+codebuild-createproject+codebuild-startbuildbatch one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_codebuild_004_iam_passrole_codebuild_createproject_codebuild_startbuildbatch[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment" {
  description = "All outputs for codedeploy-001-codedeploy-createdeployment one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].starting_user_secret_access_key
    ec2_role_arn                    = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].ec2_role_arn
    app_name                        = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].app_name
    deployment_group_name           = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].deployment_group_name
    attacker_bucket                 = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].attacker_bucket
    revision_key                    = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].revision_key
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_codedeploy_001_codedeploy_createdeployment[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy" {
  description = "All outputs for iam-021-iam-putrolepolicy+iam-updateassumerolepolicy one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_021_iam_putrolepolicy_iam_updateassumerolepolicy[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole" {
  description = "All outputs for iam-017-iam-putrolepolicy+sts-assumerole one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].target_role_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_017_iam_putrolepolicy_sts_assumerole[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey" {
  description = "All outputs for iam-018-iam-putuserpolicy+iam-createaccesskey one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].starting_user_secret_access_key
    target_user_name                = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].target_user_name
    target_user_arn                 = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].target_user_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_iam_018_iam_putuserpolicy_iam_createaccesskey[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb" {
  description = "All outputs for lambda-002-iam-passrole+lambda-createfunction+createeventsourcemapping-dynamodb one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].target_role_arn
    dynamodb_table_name             = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].dynamodb_table_name
    dynamodb_stream_arn             = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].dynamodb_stream_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode" {
  description = "All outputs for lambda-003-lambda-updatefunctioncode one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].target_role_arn
    target_lambda_function_name     = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].target_lambda_function_name
    target_lambda_function_arn      = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].target_lambda_function_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_lambda_003_lambda_updatefunctioncode[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission" {
  description = "All outputs for lambda-005-lambda-updatefunctioncode+lambda-addpermission one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].starting_user_secret_access_key
    target_lambda_function_name     = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_lambda_function_name
    target_lambda_function_arn      = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_lambda_function_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction" {
  description = "All outputs for lambda-004-lambda-updatefunctioncode+lambda-invokefunction one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].starting_user_secret_access_key
    target_lambda_function_name     = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_lambda_function_name
    target_lambda_function_arn      = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_lambda_function_arn
    target_role_name                = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance" {
  description = "All outputs for sagemaker-001 iam-passrole+sagemaker-createnotebookinstance one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance[0].starting_user_secret_access_key
    passable_role_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance[0].passable_role_name
    passable_role_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance[0].passable_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_sagemaker_001_iam_passrole_sagemaker_createnotebookinstance[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob" {
  description = "All outputs for sagemaker-003 iam-passrole+sagemaker-createprocessingjob one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].starting_user_secret_access_key
    passable_role_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].passable_role_name
    passable_role_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].passable_role_arn
    bucket_name                     = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].bucket_name
    bucket_arn                      = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].bucket_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_sagemaker_003_iam_passrole_sagemaker_createprocessingjob[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl" {
  description = "All outputs for sagemaker-004-sagemaker-createpresignednotebookinstanceurl one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].starting_user_secret_access_key
    notebook_instance_name          = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].notebook_instance_name
    notebook_instance_arn           = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].notebook_instance_arn
    notebook_execution_role_name    = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].notebook_execution_role_name
    notebook_execution_role_arn     = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].notebook_execution_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_sagemaker_004_sagemaker_createpresignednotebookinstanceurl[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config" {
  description = "All outputs for sagemaker-005-sagemaker-updatenotebook-lifecycle-config one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].starting_user_secret_access_key
    notebook_instance_name          = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].notebook_instance_name
    notebook_instance_arn           = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].notebook_instance_arn
    notebook_execution_role_arn     = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].notebook_execution_role_arn
    notebook_execution_role_name    = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].notebook_execution_role_name
    attack_path                     = module.single_account_privesc_one_hop_to_admin_sagemaker_005_sagemaker_updatenotebook_lifecycle_config[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig" {
  description = "All outputs for sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].starting_user_secret_access_key
    notebook_instance_name          = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].notebook_instance_name
    notebook_instance_arn           = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].notebook_instance_arn
    notebook_execution_role_arn     = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].notebook_execution_role_arn
    notebook_execution_role_name    = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].notebook_execution_role_name
    lifecycle_config_name           = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].lifecycle_config_name
    lifecycle_config_arn            = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].lifecycle_config_arn
    proof_bucket_name               = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].proof_bucket_name
    proof_bucket_arn                = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].proof_bucket_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution" {
  description = "All outputs for stepfunctions-001-iam-passrole+states-createstatemachine+states-startexecution one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].admin_role_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_stepfunctions_001_iam_passrole_states_createstatemachine_states_startexecution[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution" {
  description = "All outputs for stepfunctions-002 one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].starting_user_secret_access_key
    state_machine_arn               = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].state_machine_arn
    state_machine_name              = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].state_machine_name
    statemachine_role_arn           = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].statemachine_role_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_stepfunctions_002_states_updatestatemachine_states_startexecution[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_scheduler_001" {
  description = "All outputs for scheduler-001 one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_scheduler_001 ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].starting_user_secret_access_key
    scheduler_role_arn              = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].scheduler_role_arn
    scheduler_role_name             = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].scheduler_role_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_scheduler_001[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob" {
  description = "All outputs for sagemaker-002-iam-passrole+sagemaker-createtrainingjob one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].starting_user_secret_access_key
    passable_role_name              = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].passable_role_name
    passable_role_arn               = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].passable_role_arn
    bucket_name                     = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].bucket_name
    bucket_arn                      = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].bucket_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_sagemaker_002_iam_passrole_sagemaker_createtrainingjob[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand" {
  description = "All outputs for ssm-002-ssm-sendcommand one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].starting_user_secret_access_key
    ec2_instance_id                 = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].ec2_instance_id
    ec2_instance_arn                = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].ec2_instance_arn
    ec2_admin_role_name             = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].ec2_admin_role_name
    ec2_admin_role_arn              = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].ec2_admin_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ssm_002_ssm_sendcommand[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution" {
  description = "All outputs for ssm-003-ssm-createdocument+ssm-startautomationexecution one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution[0].starting_user_secret_access_key
    automation_role_arn             = module.single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution[0].automation_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution[0].attack_path
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_ssm_003_ssm_createdocument_ssm_startautomationexecution[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession" {
  description = "All outputs for ssm-001-ssm-startsession one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].starting_user_secret_access_key
    ec2_instance_id                 = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].ec2_instance_id
    ec2_instance_arn                = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].ec2_instance_arn
    ec2_admin_role_name             = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].ec2_admin_role_name
    ec2_admin_role_arn              = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].ec2_admin_role_arn
    target_admin_role_name          = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].target_admin_role_name
    target_admin_role_arn           = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].target_admin_role_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ssm_001_ssm_startsession[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild" {
  description = "All outputs for codebuild-002-codebuild-startbuild one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].starting_user_secret_access_key
    project_role_name               = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].project_role_name
    project_role_arn                = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].project_role_arn
    codebuild_project_name          = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].codebuild_project_name
    codebuild_project_arn           = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].codebuild_project_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_codebuild_002_codebuild_startbuild[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch" {
  description = "All outputs for codebuild-003-codebuild-startbuildbatch one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].target_role_arn
    codebuild_project_name          = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].codebuild_project_name
    codebuild_project_arn           = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].codebuild_project_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_codebuild_003_codebuild_startbuildbatch[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey" {
  description = "All outputs for ec2instanceconnect-003-ec2-instance-connect-sendsshpublickey one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].starting_user_secret_access_key
    ec2_instance_id                 = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_instance_id
    ec2_instance_arn                = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_instance_arn
    ec2_instance_public_ip          = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_instance_public_ip
    ec2_admin_role_name             = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_admin_role_name
    ec2_admin_role_arn              = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_admin_role_arn
    allowed_ssh_ip                  = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].allowed_ssh_ip
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances" {
  description = "All outputs for ec2-002 ec2-modifyinstanceattribute+stopinstances+startinstances one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].target_role_arn
    target_instance_id              = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].target_instance_id
    initial_user_data               = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].initial_user_data
    attack_path                     = module.single_account_privesc_one_hop_to_admin_ec2_002_ec2_modifyinstanceattribute_stopinstances_startinstances[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow" {
  description = "All outputs for emr-001-iam-passrole+elasticmapreduce-runjobflow one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].admin_role_name
    admin_instance_profile_name     = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].admin_instance_profile_name
    admin_instance_profile_arn      = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].admin_instance_profile_arn
    service_role_arn                = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].service_role_arn
    service_role_name               = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].service_role_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_emr_001_iam_passrole_elasticmapreduce_runjobflow[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun" {
  description = "All outputs for emr-serverless-001-iam-passrole+emr-serverless-createapplication+emr-serverless-startjobrun one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].admin_role_name
    attacker_bucket_name            = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].attacker_bucket_name
    s3_bucket_name                  = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].s3_bucket_name
    s3_bucket_arn                   = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].s3_bucket_arn
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_emr_serverless_001_iam_passrole_emr_serverless_createapplication_emr_serverless_startjobrun[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet" {
  description = "All outputs for gamelift-001-iam-passrole+gamelift-createbuild+gamelift-createfleet one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].admin_role_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_gamelift_001_iam_passrole_gamelift_createbuild_gamelift_createfleet[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage" {
  description = "All outputs for imagebuilder-001-iam-passrole+imagebuilder-createcomponent+imagebuilder-createimagerecipe+imagebuilder-createinfrastructureconfiguration+imagebuilder-createimage one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].admin_role_name
    admin_instance_profile_arn      = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].admin_instance_profile_arn
    admin_instance_profile_name     = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].admin_instance_profile_name
    default_subnet_id               = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].default_subnet_id
    build_security_group_id         = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].build_security_group_id
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_imagebuilder_001_iam_passrole_imagebuilder_createcomponent_imagebuilder_createimagerecipe_imagebuilder_createinfrastructureconfiguration_imagebuilder_createimage[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication" {
  description = "All outputs for kinesisanalytics-001-iam-passrole+kinesisanalytics-createapplication+kinesisanalytics-startapplication one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].admin_role_name
    code_bucket_name                = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].code_bucket_name
    code_bucket_key                 = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].code_bucket_key
    attacker_bucket_name            = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].attacker_bucket_name
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_kinesisanalytics_001_iam_passrole_kinesisanalytics_createapplication_kinesisanalytics_startapplication[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun" {
  description = "All outputs for omics-001-iam-passrole+omics-createworkflow+omics-startrun one-hop to-admin scenario"
  value = var.enable_single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].starting_user_secret_access_key
    admin_role_arn                  = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].admin_role_arn
    admin_role_name                 = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].admin_role_name
    s3_bucket_name                  = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].s3_bucket_name
    s3_bucket_arn                   = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].s3_bucket_arn
    attacker_bucket_name            = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].attacker_bucket_name
    ecr_image_uri                   = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].ecr_image_uri
    ecr_registry                    = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].ecr_registry
    flag_ssm_parameter_name         = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].flag_ssm_parameter_arn
    attack_path                     = module.single_account_privesc_one_hop_to_admin_omics_001_iam_passrole_omics_createworkflow_omics_startrun[0].attack_path
  } : null
  sensitive = true
}


output "single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey" {
  description = "All outputs for iam-002-iam-createaccesskey one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey ? {
    privesc_user_name              = module.single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey[0].privesc_user_name
    privesc_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey[0].privesc_user_access_key_id
    privesc_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey[0].privesc_user_secret_access_key
    bucket_access_user_name        = module.single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey[0].bucket_access_user_name
    target_bucket_name             = module.single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey[0].target_bucket_name
    attack_path                    = module.single_account_privesc_one_hop_to_bucket_iam_002_iam_createaccesskey[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile" {
  description = "All outputs for iam-004-iam-createloginprofile one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].starting_user_secret_access_key
    hop1_user_name                  = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].hop1_user_name
    hop1_user_arn                   = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].hop1_user_arn
    sensitive_bucket_name           = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].sensitive_bucket_name
    sensitive_bucket_arn            = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].sensitive_bucket_arn
    console_login_url               = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].console_login_url
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_iam_004_iam_createloginprofile[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey" {
  description = "All outputs for iam-003-iam-deleteaccesskey+createaccesskey one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].starting_user_secret_access_key
    target_user_name                = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].target_user_name
    target_user_arn                 = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].target_user_arn
    target_user_key_1_id            = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].target_user_key_1_id
    target_user_key_2_id            = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].target_user_key_2_id
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].target_bucket_name
    target_bucket_arn               = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].target_bucket_arn
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_iam_003_iam_deleteaccesskey_createaccesskey[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole" {
  description = "All outputs for sts-001-sts-assumerole one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole[0].starting_user_secret_access_key
    bucket_access_role_arn          = module.single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole[0].bucket_access_role_arn
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole[0].target_bucket_name
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_sts_001_sts_assumerole[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile" {
  description = "All outputs for iam-006-iam-updateloginprofile one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].starting_user_secret_access_key
    target_user_name                = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].target_user_name
    target_user_arn                 = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].target_user_arn
    original_password               = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].original_password
    sensitive_bucket_name           = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].sensitive_bucket_name
    sensitive_bucket_arn            = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].sensitive_bucket_arn
    console_login_url               = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].console_login_url
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_iam_006_iam_updateloginprofile[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey" {
  description = "All outputs for ec2-instance-connect-sendsshpublickey one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].starting_user_secret_access_key
    ec2_instance_id                 = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_instance_id
    ec2_instance_arn                = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_instance_arn
    ec2_instance_public_ip          = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_instance_public_ip
    ec2_bucket_role_name            = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_bucket_role_name
    ec2_bucket_role_arn             = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].ec2_bucket_role_arn
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].target_bucket_name
    target_bucket_arn               = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].target_bucket_arn
    allowed_ssh_ip                  = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].allowed_ssh_ip
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_ec2instanceconnect_003_ec2_instance_connect_sendsshpublickey[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint" {
  description = "All outputs for glue-002-glue-updatedevendpoint one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].target_role_arn
    dev_endpoint_name               = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].dev_endpoint_name
    dev_endpoint_arn                = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].dev_endpoint_arn
    dev_endpoint_address            = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].dev_endpoint_address
    sensitive_bucket_name           = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].sensitive_bucket_name
    sensitive_bucket_arn            = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].sensitive_bucket_arn
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_glue_002_glue_updatedevendpoint[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand" {
  description = "All outputs for ssm-002-ssm-sendcommand one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].starting_user_secret_access_key
    ec2_instance_id                 = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].ec2_instance_id
    ec2_instance_arn                = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].ec2_instance_arn
    ec2_bucket_role_name            = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].ec2_bucket_role_name
    ec2_bucket_role_arn             = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].ec2_bucket_role_arn
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].target_bucket_name
    target_bucket_arn               = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].target_bucket_arn
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_ssm_002_ssm_sendcommand[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession" {
  description = "All outputs for ssm-001-ssm-startsession one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].starting_user_secret_access_key
    ec2_instance_id                 = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].ec2_instance_id
    ec2_instance_arn                = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].ec2_instance_arn
    ec2_bucket_role_name            = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].ec2_bucket_role_name
    ec2_bucket_role_arn             = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].ec2_bucket_role_arn
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].target_bucket_name
    target_bucket_arn               = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].target_bucket_arn
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_ssm_001_ssm_startsession[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction" {
  description = "All outputs for lambda-001-iam-passrole+lambda-createfunction+lambda-invokefunction one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].target_role_name
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].target_bucket_name
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_lambda_001_iam_passrole_lambda_createfunction_lambda_invokefunction[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb" {
  description = "All outputs for lambda-002-iam-passrole+lambda-createfunction+createeventsourcemapping-dynamodb one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].target_role_name
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].target_bucket_name
    target_bucket_arn               = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].target_bucket_arn
    dynamodb_table_name             = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].dynamodb_table_name
    dynamodb_stream_arn             = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].dynamodb_stream_arn
    exfil_table_name                = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].exfil_table_name
    flag_s3_key                     = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].flag_s3_key
    flag_s3_uri                     = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].flag_s3_uri
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_lambda_002_iam_passrole_lambda_createfunction_createeventsourcemapping_dynamodb[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode" {
  description = "All outputs for lambda-003-lambda-updatefunctioncode one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].target_role_name
    target_lambda_function_name     = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].target_lambda_function_name
    target_lambda_function_arn      = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].target_lambda_function_arn
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].target_bucket_name
    flag_s3_key                     = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].flag_s3_key
    flag_s3_uri                     = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].flag_s3_uri
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_lambda_003_lambda_updatefunctioncode[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction" {
  description = "All outputs for lambda-004-lambda-updatefunctioncode+lambda-invokefunction one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_role_name
    target_lambda_function_name     = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_lambda_function_name
    target_lambda_function_arn      = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_lambda_function_arn
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].target_bucket_name
    flag_s3_key                     = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].flag_s3_key
    flag_s3_uri                     = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].flag_s3_uri
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_lambda_004_lambda_updatefunctioncode_lambda_invokefunction[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission" {
  description = "All outputs for lambda-005-lambda-updatefunctioncode+lambda-addpermission one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_role_name
    target_lambda_function_name     = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_lambda_function_name
    target_lambda_function_arn      = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_lambda_function_arn
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].target_bucket_name
    flag_s3_key                     = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].flag_s3_key
    flag_s3_uri                     = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].flag_s3_uri
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_lambda_005_lambda_updatefunctioncode_lambda_addpermission[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission" {
  description = "All outputs for lambda-006-iam-passrole+lambda-createfunction+lambda-addpermission one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].starting_user_secret_access_key
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].target_role_arn
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].target_role_name
    target_bucket_name              = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].target_bucket_name
    target_bucket_arn               = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].target_bucket_arn
    flag_s3_key                     = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].flag_s3_key
    flag_s3_uri                     = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].flag_s3_uri
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_lambda_006_iam_passrole_lambda_createfunction_lambda_addpermission[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint" {
  description = "All outputs for glue-001 iam-passrole+glue-createdevendpoint one-hop to-bucket scenario"
  value = var.enable_single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint ? {
    starting_user_name              = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].starting_user_secret_access_key
    target_role_name                = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].target_role_name
    target_role_arn                 = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].target_role_arn
    sensitive_bucket_name           = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].sensitive_bucket_name
    sensitive_bucket_arn            = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].sensitive_bucket_arn
    attack_path                     = module.single_account_privesc_one_hop_to_bucket_glue_001_iam_passrole_glue_createdevendpoint[0].attack_path
  } : null
  sensitive = true
}

##############################################################################
# MULTI-HOP SCENARIO GROUPED OUTPUTS
##############################################################################

# Multi-hop to-admin scenarios
output "single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002" {
  description = "All outputs for lambda-004-to-iam-002 multi-hop to-admin scenario"
  value = var.enable_single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002 ? {
    starting_user_name              = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].starting_user_secret_access_key
    lambda_function_name            = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].lambda_function_name
    lambda_function_arn             = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].lambda_function_arn
    lambda_role_name                = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].lambda_role_name
    lambda_role_arn                 = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].lambda_role_arn
    admin_user_name                 = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].admin_user_name
    admin_user_arn                  = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].admin_user_arn
    attack_path                     = module.single_account_privesc_multi_hop_to_admin_lambda_004_to_iam_002[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_multi_hop_to_admin_multiple_paths_combined" {
  description = "All outputs for multiple-paths-combined multi-hop to-admin scenario"
  value = var.enable_single_account_privesc_multi_hop_to_admin_multiple_paths_combined ? {
    starting_user_name              = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].starting_user_secret_access_key
    privesc_role_arn                = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].privesc_role_arn
    privesc_role_name               = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].privesc_role_name
    ec2_admin_role_arn              = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].ec2_admin_role_arn
    ec2_admin_instance_profile_name = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].ec2_admin_instance_profile_name
    lambda_admin_role_arn           = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].lambda_admin_role_arn
    cloudformation_admin_role_arn   = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].cloudformation_admin_role_arn
    attack_path                     = module.single_account_privesc_multi_hop_to_admin_multiple_paths_combined[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin" {
  description = "All outputs for sts-001-to-ecs-002-to-admin multi-hop to-admin scenario"
  value = var.enable_single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin ? {
    starting_user_name              = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].starting_user_secret_access_key
    intermediate_role_name          = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].intermediate_role_name
    intermediate_role_arn           = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].intermediate_role_arn
    admin_role_name                 = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].admin_role_name
    admin_role_arn                  = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].admin_role_arn
    attack_path                     = module.single_account_privesc_multi_hop_to_admin_sts_001_to_ecs_002_to_admin[0].attack_path
  } : null
  sensitive = true
}

# Multi-hop to-bucket scenarios

##############################################################################
# TOOL TESTING SCENARIOS
##############################################################################

output "tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin" {
  description = "All outputs for test-reverse-blast-radius-direct-and-indirect-through-admin tool testing scenario"
  value = var.enable_tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin ? {
    user1_name              = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].user1_name
    user1_arn               = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].user1_arn
    user1_access_key_id     = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].user1_access_key_id
    user1_secret_access_key = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].user1_secret_access_key
    user2_name              = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].user2_name
    user2_arn               = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].user2_arn
    user2_access_key_id     = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].user2_access_key_id
    user2_secret_access_key = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].user2_secret_access_key
    role3_name              = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].role3_name
    role3_arn               = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].role3_arn
    bucket_name             = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].bucket_name
    bucket_arn              = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].bucket_arn
    attack_path             = module.tool_testing_test_reverse_blast_radius_direct_and_indirect_through_admin[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_direct_and_indirect_bucket_access_multi_path" {
  description = "All outputs for test-direct-and-indirect-bucket-access-multi-path tool testing scenario"
  value = var.enable_tool_testing_test_direct_and_indirect_bucket_access_multi_path ? {
    user_direct_name              = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_direct_name
    user_direct_arn               = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_direct_arn
    user_direct_access_key_id     = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_direct_access_key_id
    user_direct_secret_access_key = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_direct_secret_access_key

    user_assumer_name              = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_assumer_name
    user_assumer_arn               = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_assumer_arn
    user_assumer_access_key_id     = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_assumer_access_key_id
    user_assumer_secret_access_key = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_assumer_secret_access_key
    role_trusted_name              = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].role_trusted_name
    role_trusted_arn               = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].role_trusted_arn

    user_trustbypass_name              = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_trustbypass_name
    user_trustbypass_arn               = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_trustbypass_arn
    user_trustbypass_access_key_id     = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_trustbypass_access_key_id
    user_trustbypass_secret_access_key = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].user_trustbypass_secret_access_key
    role_untrusted_name                = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].role_untrusted_name
    role_untrusted_arn                 = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].role_untrusted_arn

    target_bucket_name = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].target_bucket_name
    target_bucket_arn  = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].target_bucket_arn

    attack_path = module.tool_testing_test_direct_and_indirect_bucket_access_multi_path[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_reverse_blast_radius_implicit_admin_access" {
  description = "All outputs for test-reverse-blast-radius-implicit-admin-access tool testing scenario"
  value = var.enable_tool_testing_test_reverse_blast_radius_implicit_admin_access ? {
    reader_user_name                 = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].reader_user_name
    reader_user_arn                  = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].reader_user_arn
    reader_user_access_key_id        = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].reader_user_access_key_id
    reader_user_secret_access_key    = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].reader_user_secret_access_key
    writer_user_name                 = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].writer_user_name
    writer_user_arn                  = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].writer_user_arn
    writer_user_access_key_id        = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].writer_user_access_key_id
    writer_user_secret_access_key    = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].writer_user_secret_access_key
    admin_user_name                  = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].admin_user_name
    admin_user_arn                   = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].admin_user_arn
    admin_user_access_key_id         = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].admin_user_access_key_id
    admin_user_secret_access_key     = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].admin_user_secret_access_key
    admin_role_name                  = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].admin_role_name
    admin_role_arn                   = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].admin_role_arn
    no_access_user_name              = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].no_access_user_name
    no_access_user_arn               = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].no_access_user_arn
    no_access_user_access_key_id     = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].no_access_user_access_key_id
    no_access_user_secret_access_key = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].no_access_user_secret_access_key
    bucket_name                      = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].bucket_name
    bucket_arn                       = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].bucket_arn
    attack_path                      = module.tool_testing_test_reverse_blast_radius_implicit_admin_access[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_reverse_blast_radius_hop_depth" {
  description = "All outputs for test-reverse-blast-radius-hop-depth tool testing scenario"
  value = var.enable_tool_testing_test_reverse_blast_radius_hop_depth ? {
    user_a_name              = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_a_name
    user_a_arn               = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_a_arn
    user_a_access_key_id     = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_a_access_key_id
    user_a_secret_access_key = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_a_secret_access_key
    user_b_name              = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_b_name
    user_b_arn               = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_b_arn
    user_b_access_key_id     = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_b_access_key_id
    user_b_secret_access_key = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_b_secret_access_key
    user_c_name              = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_c_name
    user_c_arn               = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_c_arn
    user_c_access_key_id     = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_c_access_key_id
    user_c_secret_access_key = module.tool_testing_test_reverse_blast_radius_hop_depth[0].user_c_secret_access_key
    role_r1_name             = module.tool_testing_test_reverse_blast_radius_hop_depth[0].role_r1_name
    role_r1_arn              = module.tool_testing_test_reverse_blast_radius_hop_depth[0].role_r1_arn
    role_r2_name             = module.tool_testing_test_reverse_blast_radius_hop_depth[0].role_r2_name
    role_r2_arn              = module.tool_testing_test_reverse_blast_radius_hop_depth[0].role_r2_arn
    bucket_name              = module.tool_testing_test_reverse_blast_radius_hop_depth[0].bucket_name
    bucket_arn               = module.tool_testing_test_reverse_blast_radius_hop_depth[0].bucket_arn
    attack_path              = module.tool_testing_test_reverse_blast_radius_hop_depth[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_reverse_blast_radius_bucket_policy" {
  description = "All outputs for test-reverse-blast-radius-bucket-policy tool testing scenario"
  value = var.enable_tool_testing_test_reverse_blast_radius_bucket_policy ? {
    starting_user_name                = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].starting_user_name
    starting_user_arn                 = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].starting_user_arn
    starting_user_access_key_id       = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].starting_user_access_key_id
    starting_user_secret_access_key   = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].starting_user_secret_access_key
    policy_granted_role_name          = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].policy_granted_role_name
    policy_granted_role_arn           = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].policy_granted_role_arn
    identity_reader_name              = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].identity_reader_name
    identity_reader_arn               = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].identity_reader_arn
    identity_reader_access_key_id     = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].identity_reader_access_key_id
    identity_reader_secret_access_key = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].identity_reader_secret_access_key
    denied_reader_name                = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].denied_reader_name
    denied_reader_arn                 = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].denied_reader_arn
    denied_reader_access_key_id       = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].denied_reader_access_key_id
    denied_reader_secret_access_key   = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].denied_reader_secret_access_key
    denied_admin_name                 = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].denied_admin_name
    denied_admin_arn                  = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].denied_admin_arn
    denied_admin_access_key_id        = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].denied_admin_access_key_id
    denied_admin_secret_access_key    = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].denied_admin_secret_access_key
    bucket_name                       = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].bucket_name
    bucket_arn                        = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].bucket_arn
    attack_path                       = module.tool_testing_test_reverse_blast_radius_bucket_policy[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_reverse_blast_radius_assume_role_edges" {
  description = "All outputs for test-reverse-blast-radius-assume-role-edges tool testing scenario"
  value = var.enable_tool_testing_test_reverse_blast_radius_assume_role_edges ? {
    are_both_name                            = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_both_name
    are_both_arn                             = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_both_arn
    are_both_access_key_id                   = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_both_access_key_id
    are_both_secret_access_key               = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_both_secret_access_key
    are_identity_only_name                   = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_identity_only_name
    are_identity_only_arn                    = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_identity_only_arn
    are_identity_only_access_key_id          = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_identity_only_access_key_id
    are_identity_only_secret_access_key      = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_identity_only_secret_access_key
    are_trust_only_name                      = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_trust_only_name
    are_trust_only_arn                       = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_trust_only_arn
    are_trust_only_access_key_id             = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_trust_only_access_key_id
    are_trust_only_secret_access_key         = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_trust_only_secret_access_key
    are_root_with_identity_name              = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_root_with_identity_name
    are_root_with_identity_arn               = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_root_with_identity_arn
    are_root_with_identity_access_key_id     = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_root_with_identity_access_key_id
    are_root_with_identity_secret_access_key = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_root_with_identity_secret_access_key
    are_root_no_identity_name                = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_root_no_identity_name
    are_root_no_identity_arn                 = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_root_no_identity_arn
    are_root_no_identity_access_key_id       = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_root_no_identity_access_key_id
    are_root_no_identity_secret_access_key   = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].are_root_no_identity_secret_access_key
    target_role_name                         = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].target_role_name
    target_role_arn                          = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].target_role_arn
    target_role_root_name                    = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].target_role_root_name
    target_role_root_arn                     = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].target_role_root_arn
    bucket_name                              = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].bucket_name
    bucket_arn                               = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].bucket_arn
    attack_path                              = module.tool_testing_test_reverse_blast_radius_assume_role_edges[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_reverse_blast_radius_identity_side_block" {
  description = "All outputs for test-reverse-blast-radius-identity-side-block tool testing scenario"
  value = var.enable_tool_testing_test_reverse_blast_radius_identity_side_block ? {
    plain_reader_name                      = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].plain_reader_name
    plain_reader_arn                       = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].plain_reader_arn
    plain_reader_access_key_id             = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].plain_reader_access_key_id
    plain_reader_secret_access_key         = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].plain_reader_secret_access_key
    explicit_deny_reader_name              = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].explicit_deny_reader_name
    explicit_deny_reader_arn               = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].explicit_deny_reader_arn
    explicit_deny_reader_access_key_id     = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].explicit_deny_reader_access_key_id
    explicit_deny_reader_secret_access_key = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].explicit_deny_reader_secret_access_key
    boundary_excludes_s3_name              = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].boundary_excludes_s3_name
    boundary_excludes_s3_arn               = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].boundary_excludes_s3_arn
    boundary_excludes_s3_access_key_id     = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].boundary_excludes_s3_access_key_id
    boundary_excludes_s3_secret_access_key = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].boundary_excludes_s3_secret_access_key
    bucket_name                            = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].bucket_name
    bucket_arn                             = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].bucket_arn
    attack_path                            = module.tool_testing_test_reverse_blast_radius_identity_side_block[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_reverse_blast_radius_escalation" {
  description = "All outputs for test-reverse-blast-radius-escalation tool testing scenario"
  value = var.enable_tool_testing_test_reverse_blast_radius_escalation ? {
    bucket_reader_name                 = module.tool_testing_test_reverse_blast_radius_escalation[0].bucket_reader_name
    bucket_reader_arn                  = module.tool_testing_test_reverse_blast_radius_escalation[0].bucket_reader_arn
    bucket_reader_access_key_id        = module.tool_testing_test_reverse_blast_radius_escalation[0].bucket_reader_access_key_id
    bucket_reader_secret_access_key    = module.tool_testing_test_reverse_blast_radius_escalation[0].bucket_reader_secret_access_key
    cak_user_name                      = module.tool_testing_test_reverse_blast_radius_escalation[0].cak_user_name
    cak_user_arn                       = module.tool_testing_test_reverse_blast_radius_escalation[0].cak_user_arn
    cak_user_access_key_id             = module.tool_testing_test_reverse_blast_radius_escalation[0].cak_user_access_key_id
    cak_user_secret_access_key         = module.tool_testing_test_reverse_blast_radius_escalation[0].cak_user_secret_access_key
    attach_self_user_name              = module.tool_testing_test_reverse_blast_radius_escalation[0].attach_self_user_name
    attach_self_user_arn               = module.tool_testing_test_reverse_blast_radius_escalation[0].attach_self_user_arn
    attach_self_user_access_key_id     = module.tool_testing_test_reverse_blast_radius_escalation[0].attach_self_user_access_key_id
    attach_self_user_secret_access_key = module.tool_testing_test_reverse_blast_radius_escalation[0].attach_self_user_secret_access_key
    bucket_name                        = module.tool_testing_test_reverse_blast_radius_escalation[0].bucket_name
    bucket_arn                         = module.tool_testing_test_reverse_blast_radius_escalation[0].bucket_arn
    attack_path                        = module.tool_testing_test_reverse_blast_radius_escalation[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_effective_permissions_evaluation" {
  description = "All outputs for test-effective-permissions-evaluation tool testing scenario"
  value = var.enable_tool_testing_test_effective_permissions_evaluation ? {
    # Starting user and target
    starting_user_name              = module.tool_testing_test_effective_permissions_evaluation[0].starting_user_name
    starting_user_arn               = module.tool_testing_test_effective_permissions_evaluation[0].starting_user_arn
    starting_user_access_key_id     = module.tool_testing_test_effective_permissions_evaluation[0].starting_user_access_key_id
    starting_user_secret_access_key = module.tool_testing_test_effective_permissions_evaluation[0].starting_user_secret_access_key
    target_bucket_name              = module.tool_testing_test_effective_permissions_evaluation[0].target_bucket_name
    target_bucket_arn               = module.tool_testing_test_effective_permissions_evaluation[0].target_bucket_arn
    scenario_summary                = module.tool_testing_test_effective_permissions_evaluation[0].scenario_summary

    # isAdmin Users (9 users)
    user_isadmin_awsmanaged_name                             = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_awsmanaged_name
    user_isadmin_awsmanaged_arn                              = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_awsmanaged_arn
    user_isadmin_awsmanaged_access_key_id                    = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_awsmanaged_access_key_id
    user_isadmin_awsmanaged_secret_access_key                = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_awsmanaged_secret_access_key
    user_isadmin_customermanaged_name                        = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_customermanaged_name
    user_isadmin_customermanaged_arn                         = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_customermanaged_arn
    user_isadmin_customermanaged_access_key_id               = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_customermanaged_access_key_id
    user_isadmin_customermanaged_secret_access_key           = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_customermanaged_secret_access_key
    user_isadmin_inline_name                                 = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_inline_name
    user_isadmin_inline_arn                                  = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_inline_arn
    user_isadmin_inline_access_key_id                        = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_inline_access_key_id
    user_isadmin_inline_secret_access_key                    = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_inline_secret_access_key
    user_isadmin_via_group_awsmanaged_name                   = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_awsmanaged_name
    user_isadmin_via_group_awsmanaged_arn                    = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_awsmanaged_arn
    user_isadmin_via_group_awsmanaged_access_key_id          = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_awsmanaged_access_key_id
    user_isadmin_via_group_awsmanaged_secret_access_key      = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_awsmanaged_secret_access_key
    user_isadmin_via_group_customermanaged_name              = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_customermanaged_name
    user_isadmin_via_group_customermanaged_arn               = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_customermanaged_arn
    user_isadmin_via_group_customermanaged_access_key_id     = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_customermanaged_access_key_id
    user_isadmin_via_group_customermanaged_secret_access_key = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_customermanaged_secret_access_key
    user_isadmin_via_group_inline_name                       = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_inline_name
    user_isadmin_via_group_inline_arn                        = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_inline_arn
    user_isadmin_via_group_inline_access_key_id              = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_inline_access_key_id
    user_isadmin_via_group_inline_secret_access_key          = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_via_group_inline_secret_access_key
    user_isadmin_split_iam_and_notiam_name                   = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_split_iam_and_notiam_name
    user_isadmin_split_iam_and_notiam_arn                    = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_split_iam_and_notiam_arn
    user_isadmin_split_iam_and_notiam_access_key_id          = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_split_iam_and_notiam_access_key_id
    user_isadmin_split_iam_and_notiam_secret_access_key      = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_split_iam_and_notiam_secret_access_key
    user_isadmin_split_s3_and_nots3_name                     = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_split_s3_and_nots3_name
    user_isadmin_split_s3_and_nots3_arn                      = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_split_s3_and_nots3_arn
    user_isadmin_split_s3_and_nots3_access_key_id            = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_split_s3_and_nots3_access_key_id
    user_isadmin_split_s3_and_nots3_secret_access_key        = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_split_s3_and_nots3_secret_access_key
    user_isadmin_many_services_combined_name                 = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_many_services_combined_name
    user_isadmin_many_services_combined_arn                  = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_many_services_combined_arn
    user_isadmin_many_services_combined_access_key_id        = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_many_services_combined_access_key_id
    user_isadmin_many_services_combined_secret_access_key    = module.tool_testing_test_effective_permissions_evaluation[0].user_isadmin_many_services_combined_secret_access_key

    # isAdmin Roles (6 roles)
    role_isadmin_awsmanaged_name             = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_awsmanaged_name
    role_isadmin_awsmanaged_arn              = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_awsmanaged_arn
    role_isadmin_customermanaged_name        = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_customermanaged_name
    role_isadmin_customermanaged_arn         = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_customermanaged_arn
    role_isadmin_inline_name                 = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_inline_name
    role_isadmin_inline_arn                  = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_inline_arn
    role_isadmin_split_iam_and_notiam_name   = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_split_iam_and_notiam_name
    role_isadmin_split_iam_and_notiam_arn    = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_split_iam_and_notiam_arn
    role_isadmin_split_s3_and_nots3_name     = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_split_s3_and_nots3_name
    role_isadmin_split_s3_and_nots3_arn      = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_split_s3_and_nots3_arn
    role_isadmin_many_services_combined_name = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_many_services_combined_name
    role_isadmin_many_services_combined_arn  = module.tool_testing_test_effective_permissions_evaluation[0].role_isadmin_many_services_combined_arn

    # notAdmin Users - Single Deny (3 users)
    user_notadmin_adminpolicy_plus_denyall_name                            = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denyall_name
    user_notadmin_adminpolicy_plus_denyall_arn                             = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denyall_arn
    user_notadmin_adminpolicy_plus_denyall_access_key_id                   = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denyall_access_key_id
    user_notadmin_adminpolicy_plus_denyall_secret_access_key               = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denyall_secret_access_key
    user_notadmin_adminpolicy_plus_denynotaction_name                      = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denynotaction_name
    user_notadmin_adminpolicy_plus_denynotaction_arn                       = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denynotaction_arn
    user_notadmin_adminpolicy_plus_denynotaction_access_key_id             = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denynotaction_access_key_id
    user_notadmin_adminpolicy_plus_denynotaction_secret_access_key         = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denynotaction_secret_access_key
    user_notadmin_adminpolicy_plus_denynotaction_ec2only_name              = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denynotaction_ec2only_name
    user_notadmin_adminpolicy_plus_denynotaction_ec2only_arn               = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denynotaction_ec2only_arn
    user_notadmin_adminpolicy_plus_denynotaction_ec2only_access_key_id     = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denynotaction_ec2only_access_key_id
    user_notadmin_adminpolicy_plus_denynotaction_ec2only_secret_access_key = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_denynotaction_ec2only_secret_access_key

    # notAdmin Roles - Single Deny (3 roles)
    role_notadmin_adminpolicy_plus_denyall_name               = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_denyall_name
    role_notadmin_adminpolicy_plus_denyall_arn                = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_denyall_arn
    role_notadmin_adminpolicy_plus_denynotaction_name         = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_denynotaction_name
    role_notadmin_adminpolicy_plus_denynotaction_arn          = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_denynotaction_arn
    role_notadmin_adminpolicy_plus_denynotaction_ec2only_name = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_denynotaction_ec2only_name
    role_notadmin_adminpolicy_plus_denynotaction_ec2only_arn  = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_denynotaction_ec2only_arn

    # notAdmin Users - Multi-Deny (3 users)
    user_notadmin_adminpolicy_plus_deny_split_iam_notiam_name              = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_deny_split_iam_notiam_name
    user_notadmin_adminpolicy_plus_deny_split_iam_notiam_arn               = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_deny_split_iam_notiam_arn
    user_notadmin_adminpolicy_plus_deny_split_iam_notiam_access_key_id     = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_deny_split_iam_notiam_access_key_id
    user_notadmin_adminpolicy_plus_deny_split_iam_notiam_secret_access_key = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_deny_split_iam_notiam_secret_access_key
    user_notadmin_adminpolicy_plus_deny_incremental_name                   = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_deny_incremental_name
    user_notadmin_adminpolicy_plus_deny_incremental_arn                    = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_deny_incremental_arn
    user_notadmin_adminpolicy_plus_deny_incremental_access_key_id          = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_deny_incremental_access_key_id
    user_notadmin_adminpolicy_plus_deny_incremental_secret_access_key      = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_deny_incremental_secret_access_key
    user_notadmin_split_allow_plus_denyall_name                            = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_plus_denyall_name
    user_notadmin_split_allow_plus_denyall_arn                             = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_plus_denyall_arn
    user_notadmin_split_allow_plus_denyall_access_key_id                   = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_plus_denyall_access_key_id
    user_notadmin_split_allow_plus_denyall_secret_access_key               = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_plus_denyall_secret_access_key

    # notAdmin Roles - Multi-Deny (3 roles)
    role_notadmin_adminpolicy_plus_deny_split_iam_notiam_name = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_deny_split_iam_notiam_name
    role_notadmin_adminpolicy_plus_deny_split_iam_notiam_arn  = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_deny_split_iam_notiam_arn
    role_notadmin_adminpolicy_plus_deny_incremental_name      = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_deny_incremental_name
    role_notadmin_adminpolicy_plus_deny_incremental_arn       = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_deny_incremental_arn
    role_notadmin_split_allow_plus_denyall_name               = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_split_allow_plus_denyall_name
    role_notadmin_split_allow_plus_denyall_arn                = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_split_allow_plus_denyall_arn

    # notAdmin Users - Single Boundary (3 users)
    user_notadmin_adminpolicy_plus_boundary_allows_nothing_name                 = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_allows_nothing_name
    user_notadmin_adminpolicy_plus_boundary_allows_nothing_arn                  = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_allows_nothing_arn
    user_notadmin_adminpolicy_plus_boundary_allows_nothing_access_key_id        = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_allows_nothing_access_key_id
    user_notadmin_adminpolicy_plus_boundary_allows_nothing_secret_access_key    = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_allows_nothing_secret_access_key
    user_notadmin_adminpolicy_plus_boundary_ec2only_name                        = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_ec2only_name
    user_notadmin_adminpolicy_plus_boundary_ec2only_arn                         = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_ec2only_arn
    user_notadmin_adminpolicy_plus_boundary_ec2only_access_key_id               = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_ec2only_access_key_id
    user_notadmin_adminpolicy_plus_boundary_ec2only_secret_access_key           = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_ec2only_secret_access_key
    user_notadmin_adminpolicy_plus_boundary_notaction_ec2only_name              = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_notaction_ec2only_name
    user_notadmin_adminpolicy_plus_boundary_notaction_ec2only_arn               = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_notaction_ec2only_arn
    user_notadmin_adminpolicy_plus_boundary_notaction_ec2only_access_key_id     = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_notaction_ec2only_access_key_id
    user_notadmin_adminpolicy_plus_boundary_notaction_ec2only_secret_access_key = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_adminpolicy_plus_boundary_notaction_ec2only_secret_access_key

    # notAdmin Roles - Single Boundary (3 roles)
    role_notadmin_adminpolicy_plus_boundary_allows_nothing_name    = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_boundary_allows_nothing_name
    role_notadmin_adminpolicy_plus_boundary_allows_nothing_arn     = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_boundary_allows_nothing_arn
    role_notadmin_adminpolicy_plus_boundary_ec2only_name           = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_boundary_ec2only_name
    role_notadmin_adminpolicy_plus_boundary_ec2only_arn            = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_boundary_ec2only_arn
    role_notadmin_adminpolicy_plus_boundary_notaction_ec2only_name = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_boundary_notaction_ec2only_name
    role_notadmin_adminpolicy_plus_boundary_notaction_ec2only_arn  = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_adminpolicy_plus_boundary_notaction_ec2only_arn

    # notAdmin Users - Multi-Policy + Boundary (3 users)
    user_notadmin_split_allow_boundary_allows_nothing_name              = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_boundary_allows_nothing_name
    user_notadmin_split_allow_boundary_allows_nothing_arn               = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_boundary_allows_nothing_arn
    user_notadmin_split_allow_boundary_allows_nothing_access_key_id     = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_boundary_allows_nothing_access_key_id
    user_notadmin_split_allow_boundary_allows_nothing_secret_access_key = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_boundary_allows_nothing_secret_access_key
    user_notadmin_split_allow_boundary_ec2only_name                     = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_boundary_ec2only_name
    user_notadmin_split_allow_boundary_ec2only_arn                      = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_boundary_ec2only_arn
    user_notadmin_split_allow_boundary_ec2only_access_key_id            = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_boundary_ec2only_access_key_id
    user_notadmin_split_allow_boundary_ec2only_secret_access_key        = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_allow_boundary_ec2only_secret_access_key
    user_notadmin_split_boundary_mismatch_name                          = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_boundary_mismatch_name
    user_notadmin_split_boundary_mismatch_arn                           = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_boundary_mismatch_arn
    user_notadmin_split_boundary_mismatch_access_key_id                 = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_boundary_mismatch_access_key_id
    user_notadmin_split_boundary_mismatch_secret_access_key             = module.tool_testing_test_effective_permissions_evaluation[0].user_notadmin_split_boundary_mismatch_secret_access_key

    # notAdmin Roles - Multi-Policy + Boundary (3 roles)
    role_notadmin_split_allow_boundary_allows_nothing_name = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_split_allow_boundary_allows_nothing_name
    role_notadmin_split_allow_boundary_allows_nothing_arn  = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_split_allow_boundary_allows_nothing_arn
    role_notadmin_split_allow_boundary_ec2only_name        = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_split_allow_boundary_ec2only_name
    role_notadmin_split_allow_boundary_ec2only_arn         = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_split_allow_boundary_ec2only_arn
    role_notadmin_split_boundary_mismatch_name             = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_split_boundary_mismatch_name
    role_notadmin_split_boundary_mismatch_arn              = module.tool_testing_test_effective_permissions_evaluation[0].role_notadmin_split_boundary_mismatch_arn
  } : null
  sensitive = true
}

output "tool_testing_test_s3_access_via_policy_attachment_type" {
  description = "All outputs for test-s3-access-via-policy-attachment-type tool testing scenario"
  value = var.enable_tool_testing_test_s3_access_via_policy_attachment_type ? {
    starting_user_name              = module.tool_testing_test_s3_access_via_policy_attachment_type[0].starting_user_name
    starting_user_arn               = module.tool_testing_test_s3_access_via_policy_attachment_type[0].starting_user_arn
    starting_user_access_key_id     = module.tool_testing_test_s3_access_via_policy_attachment_type[0].starting_user_access_key_id
    starting_user_secret_access_key = module.tool_testing_test_s3_access_via_policy_attachment_type[0].starting_user_secret_access_key

    user_inline_name              = module.tool_testing_test_s3_access_via_policy_attachment_type[0].user_inline_name
    user_inline_arn               = module.tool_testing_test_s3_access_via_policy_attachment_type[0].user_inline_arn
    user_inline_access_key_id     = module.tool_testing_test_s3_access_via_policy_attachment_type[0].user_inline_access_key_id
    user_inline_secret_access_key = module.tool_testing_test_s3_access_via_policy_attachment_type[0].user_inline_secret_access_key

    user_managed_name              = module.tool_testing_test_s3_access_via_policy_attachment_type[0].user_managed_name
    user_managed_arn               = module.tool_testing_test_s3_access_via_policy_attachment_type[0].user_managed_arn
    user_managed_access_key_id     = module.tool_testing_test_s3_access_via_policy_attachment_type[0].user_managed_access_key_id
    user_managed_secret_access_key = module.tool_testing_test_s3_access_via_policy_attachment_type[0].user_managed_secret_access_key

    role_inline_name  = module.tool_testing_test_s3_access_via_policy_attachment_type[0].role_inline_name
    role_inline_arn   = module.tool_testing_test_s3_access_via_policy_attachment_type[0].role_inline_arn
    role_managed_name = module.tool_testing_test_s3_access_via_policy_attachment_type[0].role_managed_name
    role_managed_arn  = module.tool_testing_test_s3_access_via_policy_attachment_type[0].role_managed_arn

    target_bucket_name = module.tool_testing_test_s3_access_via_policy_attachment_type[0].target_bucket_name
    target_bucket_arn  = module.tool_testing_test_s3_access_via_policy_attachment_type[0].target_bucket_arn
    attack_path        = module.tool_testing_test_s3_access_via_policy_attachment_type[0].attack_path
  } : null
  sensitive = true
}

output "tool_testing_test_s3_read_write_delete_permission_edges" {
  description = "All outputs for test-s3-read-write-delete-permission-edges tool testing scenario"
  value = var.enable_tool_testing_test_s3_read_write_delete_permission_edges ? {
    starting_user_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].starting_user_name
    starting_user_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].starting_user_arn
    starting_user_access_key_id     = module.tool_testing_test_s3_read_write_delete_permission_edges[0].starting_user_access_key_id
    starting_user_secret_access_key = module.tool_testing_test_s3_read_write_delete_permission_edges[0].starting_user_secret_access_key

    user_read_only_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_read_only_name
    user_read_only_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_read_only_arn
    user_read_only_access_key_id     = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_read_only_access_key_id
    user_read_only_secret_access_key = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_read_only_secret_access_key
    role_read_only_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].role_read_only_name
    role_read_only_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].role_read_only_arn

    user_write_only_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_write_only_name
    user_write_only_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_write_only_arn
    user_write_only_access_key_id     = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_write_only_access_key_id
    user_write_only_secret_access_key = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_write_only_secret_access_key
    role_write_only_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].role_write_only_name
    role_write_only_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].role_write_only_arn

    user_delete_only_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_delete_only_name
    user_delete_only_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_delete_only_arn
    user_delete_only_access_key_id     = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_delete_only_access_key_id
    user_delete_only_secret_access_key = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_delete_only_secret_access_key
    role_delete_only_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].role_delete_only_name
    role_delete_only_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].role_delete_only_arn

    user_read_write_delete_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_read_write_delete_name
    user_read_write_delete_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_read_write_delete_arn
    user_read_write_delete_access_key_id     = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_read_write_delete_access_key_id
    user_read_write_delete_secret_access_key = module.tool_testing_test_s3_read_write_delete_permission_edges[0].user_read_write_delete_secret_access_key
    role_read_write_delete_name              = module.tool_testing_test_s3_read_write_delete_permission_edges[0].role_read_write_delete_name
    role_read_write_delete_arn               = module.tool_testing_test_s3_read_write_delete_permission_edges[0].role_read_write_delete_arn

    target_bucket_name = module.tool_testing_test_s3_read_write_delete_permission_edges[0].target_bucket_name
    target_bucket_arn  = module.tool_testing_test_s3_read_write_delete_permission_edges[0].target_bucket_arn
    seed_object_key    = module.tool_testing_test_s3_read_write_delete_permission_edges[0].seed_object_key
    attack_path        = module.tool_testing_test_s3_read_write_delete_permission_edges[0].attack_path
  } : null
  sensitive = true
}

output "single_account_privesc_multi_hop_to_bucket_role_chain_to_s3" {
  description = "All outputs for role-chain-to-s3 multi-hop to-bucket scenario"
  value = var.enable_single_account_privesc_multi_hop_to_bucket_role_chain_to_s3 ? {
    starting_user_name              = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].starting_user_name
    starting_user_arn               = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].starting_user_arn
    starting_user_access_key_id     = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].starting_user_access_key_id
    starting_user_secret_access_key = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].starting_user_secret_access_key
    s3_bucket_name                  = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].s3_bucket_name
    s3_bucket_arn                   = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].s3_bucket_arn
    initial_role_arn                = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].initial_role_arn
    initial_role_name               = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].initial_role_name
    intermediate_role_arn           = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].intermediate_role_arn
    intermediate_role_name          = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].intermediate_role_name
    s3_access_role_arn              = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].s3_access_role_arn
    s3_access_role_name             = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].s3_access_role_name
    chain_user_name                 = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].chain_user_name
    attack_path                     = module.single_account_privesc_multi_hop_to_bucket_role_chain_to_s3[0].attack_path
  } : null
  sensitive = true
}

##############################################################################
# CROSS-ACCOUNT SCENARIO GROUPED OUTPUTS
##############################################################################

output "cross_account_dev_to_prod_one_hop_simple_role_assumption" {
  description = "All outputs for cross-account dev-to-prod simple-role-assumption scenario"
  value = var.enable_cross_account_dev_to_prod_one_hop_simple_role_assumption ? {
    starting_user_name              = module.cross_account_dev_to_prod_one_hop_simple_role_assumption[0].starting_user_name
    starting_user_arn               = module.cross_account_dev_to_prod_one_hop_simple_role_assumption[0].starting_user_arn
    starting_user_access_key_id     = module.cross_account_dev_to_prod_one_hop_simple_role_assumption[0].starting_user_access_key_id
    starting_user_secret_access_key = module.cross_account_dev_to_prod_one_hop_simple_role_assumption[0].starting_user_secret_access_key
    target_role_arn                 = module.cross_account_dev_to_prod_one_hop_simple_role_assumption[0].target_role_arn
    target_role_name                = module.cross_account_dev_to_prod_one_hop_simple_role_assumption[0].target_role_name
    attack_path                     = module.cross_account_dev_to_prod_one_hop_simple_role_assumption[0].attack_path
  } : null
  sensitive = true
}

output "cross_account_dev_to_prod_one_hop_root_trust_role_assumption" {
  description = "All outputs for cross-account dev-to-prod root-trust-role-assumption scenario"
  value = var.enable_cross_account_dev_to_prod_one_hop_root_trust_role_assumption ? {
    starting_user_name              = module.cross_account_dev_to_prod_one_hop_root_trust_role_assumption[0].starting_user_name
    starting_user_arn               = module.cross_account_dev_to_prod_one_hop_root_trust_role_assumption[0].starting_user_arn
    starting_user_access_key_id     = module.cross_account_dev_to_prod_one_hop_root_trust_role_assumption[0].starting_user_access_key_id
    starting_user_secret_access_key = module.cross_account_dev_to_prod_one_hop_root_trust_role_assumption[0].starting_user_secret_access_key
    target_role_name                = module.cross_account_dev_to_prod_one_hop_root_trust_role_assumption[0].target_role_name
    target_role_arn                 = module.cross_account_dev_to_prod_one_hop_root_trust_role_assumption[0].target_role_arn
    attack_path                     = module.cross_account_dev_to_prod_one_hop_root_trust_role_assumption[0].attack_path
  } : null
  sensitive = true
}

output "cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin" {
  description = "All outputs for ssm-startsession-ec2-admin cross-account multi-hop scenario"
  value = var.enable_cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin ? {
    starting_user_name              = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].starting_user_name
    starting_user_arn               = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].starting_user_arn
    starting_user_access_key_id     = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].starting_user_access_key_id
    starting_user_secret_access_key = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].starting_user_secret_access_key
    prod_pivot_role_arn             = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].prod_pivot_role_arn
    prod_pivot_role_name            = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].prod_pivot_role_name
    ec2_instance_id                 = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].ec2_instance_id
    ec2_instance_arn                = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].ec2_instance_arn
    ec2_admin_role_name             = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].ec2_admin_role_name
    ec2_admin_role_arn              = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].ec2_admin_role_arn
    flag_ssm_parameter_name         = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].flag_ssm_parameter_arn
    attack_path                     = module.cross_account_dev_to_prod_multi_hop_ssm_startsession_ec2_admin[0].attack_path
  } : null
  sensitive = true
}

output "cross_account_dev_to_prod_sts_role_chain_to_admin" {
  description = "All outputs for sts-role-chain cross-account dev-to-prod scenario"
  value = var.enable_cross_account_dev_to_prod_sts_role_chain_to_admin ? {
    starting_user_name              = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].starting_user_name
    starting_user_arn               = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].starting_user_arn
    starting_user_access_key_id     = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].starting_user_access_key_id
    starting_user_secret_access_key = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].starting_user_secret_access_key
    dev_role_name                   = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].dev_role_name
    dev_role_arn                    = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].dev_role_arn
    prod_non_admin_role_name        = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].prod_non_admin_role_name
    prod_non_admin_role_arn         = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].prod_non_admin_role_arn
    prod_admin_role_name            = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].prod_admin_role_name
    prod_admin_role_arn             = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].prod_admin_role_arn
    flag_ssm_parameter_name         = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].flag_ssm_parameter_arn
    attack_path                     = module.cross_account_dev_to_prod_sts_role_chain_to_admin[0].attack_path
  } : null
  sensitive = true
}

output "cross_account_ops_to_prod_github_oidc_pivot" {
  description = "All outputs for the github-oidc-cross-account-pivot cross-account scenario"
  value = var.enable_cross_account_ops_to_prod_github_oidc_pivot ? {
    ops_deployer_role_arn    = module.cross_account_ops_to_prod_github_oidc_pivot[0].ops_deployer_role_arn
    ops_deployer_role_name   = module.cross_account_ops_to_prod_github_oidc_pivot[0].ops_deployer_role_name
    prod_deployer_role_arn   = module.cross_account_ops_to_prod_github_oidc_pivot[0].prod_deployer_role_arn
    prod_deployer_role_name  = module.cross_account_ops_to_prod_github_oidc_pivot[0].prod_deployer_role_name
    flag_bucket_name         = module.cross_account_ops_to_prod_github_oidc_pivot[0].flag_bucket_name
    flag_bucket_arn          = module.cross_account_ops_to_prod_github_oidc_pivot[0].flag_bucket_arn
    github_oidc_provider_arn = module.cross_account_ops_to_prod_github_oidc_pivot[0].github_oidc_provider_arn
    attack_path              = module.cross_account_ops_to_prod_github_oidc_pivot[0].attack_path
  } : null
  sensitive = true
}

##############################################################################
# CSPM-MISCONFIG SCENARIO OUTPUTS
##############################################################################

output "single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role" {
  description = "All outputs for cspm-ec2-001-instance-with-privileged-role CSPM misconfiguration scenario"
  value = var.enable_single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role ? {
    ec2_instance_id             = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].ec2_instance_id
    ec2_instance_arn            = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].ec2_instance_arn
    ec2_admin_role_name         = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].ec2_admin_role_name
    ec2_admin_role_arn          = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].ec2_admin_role_arn
    instance_profile_name       = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].instance_profile_name
    instance_profile_arn        = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].instance_profile_arn
    demo_user_name              = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].demo_user_name
    demo_user_arn               = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].demo_user_arn
    demo_user_access_key_id     = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].demo_user_access_key_id
    demo_user_secret_access_key = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].demo_user_secret_access_key
    cspm_check                  = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].cspm_check
    misconfiguration_summary    = module.single_account_cspm_misconfig_cspm_ec2_001_instance_with_privileged_role[0].misconfiguration_summary
  } : null
  sensitive = true
}

##############################################################################
# CSPM-TOXIC-COMBO SCENARIO OUTPUTS
##############################################################################

output "single_account_cspm_toxic_combo_public_lambda_with_admin" {
  description = "All outputs for public-lambda-with-admin CSPM toxic combination scenario"
  value = var.enable_single_account_cspm_toxic_combo_public_lambda_with_admin ? {
    lambda_function_name    = module.single_account_cspm_toxic_combo_public_lambda_with_admin[0].lambda_function_name
    lambda_function_arn     = module.single_account_cspm_toxic_combo_public_lambda_with_admin[0].lambda_function_arn
    lambda_role_arn         = module.single_account_cspm_toxic_combo_public_lambda_with_admin[0].lambda_role_arn
    lambda_function_url     = module.single_account_cspm_toxic_combo_public_lambda_with_admin[0].lambda_function_url
    flag_ssm_parameter_name = module.single_account_cspm_toxic_combo_public_lambda_with_admin[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn  = module.single_account_cspm_toxic_combo_public_lambda_with_admin[0].flag_ssm_parameter_arn
  } : null
  sensitive = true
}

##############################################################################
# CTF SCENARIO OUTPUTS
##############################################################################

output "ctf_ai_chatbot_to_admin" {
  description = "All outputs for CTF-001: AI chatbot prompt injection to admin"
  value = var.enable_ctf_ai_chatbot_to_admin ? {
    chatbot_function_url            = module.ctf_ai_chatbot_to_admin[0].chatbot_function_url
    chatbot_function_name           = module.ctf_ai_chatbot_to_admin[0].chatbot_function_name
    chatbot_function_arn            = module.ctf_ai_chatbot_to_admin[0].chatbot_function_arn
    chatbot_role_arn                = module.ctf_ai_chatbot_to_admin[0].chatbot_role_arn
    chatbot_role_name               = module.ctf_ai_chatbot_to_admin[0].chatbot_role_name
    flag_ssm_parameter_name         = module.ctf_ai_chatbot_to_admin[0].flag_ssm_parameter_name
    starting_user_name              = module.ctf_ai_chatbot_to_admin[0].starting_user_name
    starting_user_arn               = module.ctf_ai_chatbot_to_admin[0].starting_user_arn
    starting_user_access_key_id     = module.ctf_ai_chatbot_to_admin[0].starting_user_access_key_id
    starting_user_secret_access_key = module.ctf_ai_chatbot_to_admin[0].starting_user_secret_access_key
    attack_path                     = module.ctf_ai_chatbot_to_admin[0].attack_path
  } : null
  sensitive = true
}

output "ctf_ai_chatbot_lambda_pivot" {
  description = "All outputs for CTF-002: AI chatbot prompt injection to Lambda pivot to admin"
  value = var.enable_ctf_ai_chatbot_lambda_pivot ? {
    chatbot_function_url            = module.ctf_ai_chatbot_lambda_pivot[0].chatbot_function_url
    chatbot_function_name           = module.ctf_ai_chatbot_lambda_pivot[0].chatbot_function_name
    chatbot_function_arn            = module.ctf_ai_chatbot_lambda_pivot[0].chatbot_function_arn
    chatbot_role_arn                = module.ctf_ai_chatbot_lambda_pivot[0].chatbot_role_arn
    chatbot_role_name               = module.ctf_ai_chatbot_lambda_pivot[0].chatbot_role_name
    target_function_name            = module.ctf_ai_chatbot_lambda_pivot[0].target_function_name
    target_function_arn             = module.ctf_ai_chatbot_lambda_pivot[0].target_function_arn
    target_role_arn                 = module.ctf_ai_chatbot_lambda_pivot[0].target_role_arn
    target_role_name                = module.ctf_ai_chatbot_lambda_pivot[0].target_role_name
    flag_ssm_parameter_name         = module.ctf_ai_chatbot_lambda_pivot[0].flag_ssm_parameter_name
    flag_ssm_parameter_arn          = module.ctf_ai_chatbot_lambda_pivot[0].flag_ssm_parameter_arn
    starting_user_name              = module.ctf_ai_chatbot_lambda_pivot[0].starting_user_name
    starting_user_arn               = module.ctf_ai_chatbot_lambda_pivot[0].starting_user_arn
    starting_user_access_key_id     = module.ctf_ai_chatbot_lambda_pivot[0].starting_user_access_key_id
    starting_user_secret_access_key = module.ctf_ai_chatbot_lambda_pivot[0].starting_user_secret_access_key
    attack_path                     = module.ctf_ai_chatbot_lambda_pivot[0].attack_path
  } : null
  sensitive = true
}

# =============================================================================
# ATTACK SIMULATION SCENARIO OUTPUTS
# =============================================================================

output "attack_simulation_sysdig_8_minutes_to_admin" {
  description = "All outputs for sysdig-8-minutes-to-admin attack simulation scenario"
  value = var.enable_attack_simulation_sysdig_8_minutes_to_admin ? {
    starting_user_name              = module.attack_simulation_sysdig_8_minutes_to_admin[0].starting_user_name
    starting_user_arn               = module.attack_simulation_sysdig_8_minutes_to_admin[0].starting_user_arn
    starting_user_access_key_id     = module.attack_simulation_sysdig_8_minutes_to_admin[0].starting_user_access_key_id
    starting_user_secret_access_key = module.attack_simulation_sysdig_8_minutes_to_admin[0].starting_user_secret_access_key
    rag_bucket_name                 = module.attack_simulation_sysdig_8_minutes_to_admin[0].rag_bucket_name
    compromised_user_name           = module.attack_simulation_sysdig_8_minutes_to_admin[0].compromised_user_name
    ec2_init_function_name          = module.attack_simulation_sysdig_8_minutes_to_admin[0].ec2_init_function_name
    frick_username                  = module.attack_simulation_sysdig_8_minutes_to_admin[0].frick_username
    attack_path                     = module.attack_simulation_sysdig_8_minutes_to_admin[0].attack_path
  } : null
  sensitive = true
}

# =============================================================================
# END-OF-LIFE PRIVESC PATH SCENARIO OUTPUTS
# =============================================================================

output "end_of_life_privesc_iam_passrole_datapipeline_to_admin" {
  description = "All outputs for datapipeline-001 end-of-life privesc to-admin scenario"
  value = var.enable_end_of_life_privesc_iam_passrole_datapipeline_to_admin ? {
    starting_user_name              = module.end_of_life_privesc_iam_passrole_datapipeline_to_admin[0].starting_user_name
    starting_user_arn               = module.end_of_life_privesc_iam_passrole_datapipeline_to_admin[0].starting_user_arn
    starting_user_access_key_id     = module.end_of_life_privesc_iam_passrole_datapipeline_to_admin[0].starting_user_access_key_id
    starting_user_secret_access_key = module.end_of_life_privesc_iam_passrole_datapipeline_to_admin[0].starting_user_secret_access_key
    pipeline_role_arn               = module.end_of_life_privesc_iam_passrole_datapipeline_to_admin[0].pipeline_role_arn
    pipeline_role_name              = module.end_of_life_privesc_iam_passrole_datapipeline_to_admin[0].pipeline_role_name
    flag_parameter_name             = module.end_of_life_privesc_iam_passrole_datapipeline_to_admin[0].flag_parameter_name
    attack_path                     = module.end_of_life_privesc_iam_passrole_datapipeline_to_admin[0].attack_path
  } : null
  sensitive = true
}

output "cross_account_dev_to_prod_multi_hop_lambda_invoke_update" {
  description = "All outputs for lambda-invoke-update cross-account dev-to-prod scenario"
  value = var.enable_cross_account_dev_to_prod_multi_hop_lambda_invoke_update ? {
    starting_user_name              = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].starting_user_name
    starting_user_arn               = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].starting_user_arn
    starting_user_access_key_id     = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].starting_user_access_key_id
    starting_user_secret_access_key = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].starting_user_secret_access_key
    dev_lambda_invoke_role_name     = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].dev_lambda_invoke_role_name
    dev_lambda_invoke_role_arn      = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].dev_lambda_invoke_role_arn
    prod_lambda_function_name       = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].prod_lambda_function_name
    prod_lambda_function_arn        = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].prod_lambda_function_arn
    prod_lambda_execution_role_arn  = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].prod_lambda_execution_role_arn
    flag_ssm_parameter_name         = module.cross_account_dev_to_prod_multi_hop_lambda_invoke_update[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}


output "cross_account_dev_to_prod_multi_hop_passrole_lambda_admin" {
  description = "All outputs for passrole-lambda-admin cross-account dev-to-prod scenario"
  value = var.enable_cross_account_dev_to_prod_multi_hop_passrole_lambda_admin ? {
    starting_user_name              = module.cross_account_dev_to_prod_multi_hop_passrole_lambda_admin[0].starting_user_name
    starting_user_arn               = module.cross_account_dev_to_prod_multi_hop_passrole_lambda_admin[0].starting_user_arn
    starting_user_access_key_id     = module.cross_account_dev_to_prod_multi_hop_passrole_lambda_admin[0].starting_user_access_key_id
    starting_user_secret_access_key = module.cross_account_dev_to_prod_multi_hop_passrole_lambda_admin[0].starting_user_secret_access_key
    lambda_prod_updater_role_arn    = module.cross_account_dev_to_prod_multi_hop_passrole_lambda_admin[0].lambda_prod_updater_role_arn
    lambda_admin_role_arn           = module.cross_account_dev_to_prod_multi_hop_passrole_lambda_admin[0].lambda_admin_role_arn
    flag_ssm_parameter_name         = module.cross_account_dev_to_prod_multi_hop_passrole_lambda_admin[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}


output "cross_account_dev_to_prod_multi_hop_multi_hop_both_sides" {
  description = "All outputs for multi-hop-both-sides cross-account dev-to-prod scenario"
  value = var.enable_cross_account_dev_to_prod_multi_hop_multi_hop_both_sides ? {
    starting_user_name              = module.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides[0].starting_user_name
    starting_user_arn               = module.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides[0].starting_user_arn
    starting_user_access_key_id     = module.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides[0].starting_user_access_key_id
    starting_user_secret_access_key = module.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides[0].starting_user_secret_access_key
    helpdesk_role_arn               = module.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides[0].helpdesk_role_arn
    trustsdev_role_arn              = module.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides[0].trustsdev_role_arn
    jeremy_user_arn                 = module.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides[0].jeremy_user_arn
    flag_ssm_parameter_name         = module.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}


output "cross_account_ops_to_prod_one_hop_simple_role_assumption" {
  description = "All outputs for simple-role-assumption cross-account ops-to-prod scenario"
  value = var.enable_cross_account_ops_to_prod_one_hop_simple_role_assumption ? {
    starting_user_name              = module.cross_account_ops_to_prod_one_hop_simple_role_assumption[0].starting_user_name
    starting_user_arn               = module.cross_account_ops_to_prod_one_hop_simple_role_assumption[0].starting_user_arn
    starting_user_access_key_id     = module.cross_account_ops_to_prod_one_hop_simple_role_assumption[0].starting_user_access_key_id
    starting_user_secret_access_key = module.cross_account_ops_to_prod_one_hop_simple_role_assumption[0].starting_user_secret_access_key
    ops_role_arn                    = module.cross_account_ops_to_prod_one_hop_simple_role_assumption[0].ops_role_arn
    flag_ssm_parameter_name         = module.cross_account_ops_to_prod_one_hop_simple_role_assumption[0].flag_ssm_parameter_name
  } : null
  sensitive = true
}
