
output "admin_user_for_cleanup_name" {
  description = "Name of the admin user for cleanup scripts in prod environment"
  value       = aws_iam_user.admin_user_for_cleanup.name
}

output "admin_user_for_cleanup_arn" {
  description = "ARN of the admin user for cleanup scripts in prod environment"
  value       = aws_iam_user.admin_user_for_cleanup.arn
}

output "admin_user_for_cleanup_access_key_id" {
  description = "Access key ID for the admin user for cleanup scripts in prod environment"
  value       = aws_iam_access_key.admin_user_for_cleanup.id
  sensitive   = true
}

output "admin_user_for_cleanup_secret_access_key" {
  description = "Secret access key for the admin user for cleanup scripts in prod environment"
  value       = aws_iam_access_key.admin_user_for_cleanup.secret
  sensitive   = true
}

output "readonly_user_access_key_id" {
  description = "Access key ID for the readonly user in prod environment"
  value       = aws_iam_access_key.readonly_user.id
  sensitive   = true
}

output "readonly_user_secret_access_key" {
  description = "Secret access key for the readonly user in prod environment"
  value       = aws_iam_access_key.readonly_user.secret
  sensitive   = true
}

output "apprunner_service_linked_role_id" {
  description = "ID of the App Runner service-linked role"
  value       = length(aws_iam_service_linked_role.apprunner) > 0 ? aws_iam_service_linked_role.apprunner[0].id : "arn:aws:iam::${var.account_id}:role/aws-service-role/apprunner.amazonaws.com/AWSServiceRoleForAppRunner"
}

output "batch_service_linked_role_id" {
  description = "ID of the AWS Batch service-linked role"
  value       = length(aws_iam_service_linked_role.batch) > 0 ? aws_iam_service_linked_role.batch[0].id : "arn:aws:iam::${var.account_id}:role/aws-service-role/batch.amazonaws.com/AWSServiceRoleForBatch"
}

output "recon_baseline_policy_arn" {
  description = "ARN of the pl-recon-baseline situational-awareness policy (read-only IAM enumeration for blind lab play)"
  value       = aws_iam_policy.recon_baseline.arn
}
