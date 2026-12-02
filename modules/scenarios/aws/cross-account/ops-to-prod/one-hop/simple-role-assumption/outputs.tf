output "flag_ssm_parameter_name" {
  description = "Name of the SSM parameter containing the CTF flag"
  value       = aws_ssm_parameter.flag.name
}

output "flag_ssm_parameter_arn" {
  description = "ARN of the SSM parameter containing the CTF flag"
  value       = aws_ssm_parameter.flag.arn
}


# Starting user outputs (required by plabs TUI and demo scripts)
output "starting_user_name" {
  description = "Name of the scenario-specific starting user in the operations account"
  value       = aws_iam_user.starting_user.name
}

output "starting_user_arn" {
  description = "ARN of the scenario-specific starting user in the operations account"
  value       = aws_iam_user.starting_user.arn
}

output "starting_user_access_key_id" {
  description = "Access key ID for the scenario-specific starting user"
  value       = aws_iam_access_key.starting_user.id
  sensitive   = true
}

output "starting_user_secret_access_key" {
  description = "Secret access key for the scenario-specific starting user"
  value       = aws_iam_access_key.starting_user.secret
  sensitive   = true
}

output "ops_role_arn" {
  description = "ARN of the operations role with sts:AssumeRole on *"
  value       = aws_iam_role.ops_role_with_assumeRole_star.arn
}
