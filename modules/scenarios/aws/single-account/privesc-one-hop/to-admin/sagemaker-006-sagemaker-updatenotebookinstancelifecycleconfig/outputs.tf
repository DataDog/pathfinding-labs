# Scenario-specific starting user outputs (REQUIRED FOR ALL SCENARIOS)
output "starting_user_arn" {
  description = "ARN of the scenario-specific starting user"
  value       = aws_iam_user.starting_user.arn
}

output "starting_user_name" {
  description = "Name of the scenario-specific starting user"
  value       = aws_iam_user.starting_user.name
}

output "starting_user_access_key_id" {
  description = "Access key ID for the scenario-specific starting user"
  value       = aws_iam_access_key.starting_user_key.id
  sensitive   = true
}

output "starting_user_secret_access_key" {
  description = "Secret access key for the scenario-specific starting user"
  value       = aws_iam_access_key.starting_user_key.secret
  sensitive   = true
}

# Notebook instance outputs
output "notebook_instance_name" {
  description = "Name of the SageMaker notebook instance"
  value       = aws_sagemaker_notebook_instance.target_notebook.name
}

output "notebook_instance_arn" {
  description = "ARN of the SageMaker notebook instance"
  value       = aws_sagemaker_notebook_instance.target_notebook.arn
}

# Lifecycle configuration outputs
output "lifecycle_config_name" {
  description = "Name of the SageMaker notebook instance lifecycle configuration"
  value       = aws_sagemaker_notebook_instance_lifecycle_configuration.lifecycle_config.name
}

output "lifecycle_config_arn" {
  description = "ARN of the SageMaker notebook instance lifecycle configuration"
  value       = aws_sagemaker_notebook_instance_lifecycle_configuration.lifecycle_config.arn
}

# Notebook execution role outputs
output "notebook_execution_role_arn" {
  description = "ARN of the notebook execution role (admin target)"
  value       = aws_iam_role.notebook_execution_role.arn
}

output "notebook_execution_role_name" {
  description = "Name of the notebook execution role"
  value       = aws_iam_role.notebook_execution_role.name
}

# Proof bucket outputs
output "proof_bucket_name" {
  description = "Name of the S3 bucket for staging scripts and proof of exploitation"
  value       = aws_s3_bucket.proof_bucket.id
}

output "proof_bucket_arn" {
  description = "ARN of the S3 bucket for staging scripts and proof of exploitation"
  value       = aws_s3_bucket.proof_bucket.arn
}

# Attack path
output "attack_path" {
  description = "Description of the attack path"
  value       = "User (pl-prod-sagemaker-006-to-admin-starting-user) → UpdateNotebookInstanceLifecycleConfig (inject malicious OnStart into existing config) → StopNotebookInstance → StartNotebookInstance → OnStart executes with notebook's admin role (pl-prod-sagemaker-006-to-admin-notebook-role) → ssm:GetParameter → CTF flag"
}

# CTF flag outputs
output "flag_ssm_parameter_name" {
  description = "Name of the SSM parameter containing the CTF flag"
  value       = aws_ssm_parameter.flag.name
}

output "flag_ssm_parameter_arn" {
  description = "ARN of the SSM parameter containing the CTF flag"
  value       = aws_ssm_parameter.flag.arn
}
