output "josh_user_name" {
  description = "The name of the Josh user in dev"
  value       = aws_iam_user.josh.name
}

output "josh_user_arn" {
  description = "The ARN of the Josh user in dev"
  value       = aws_iam_user.josh.arn
}

output "helpdesk_role_name" {
  description = "The name of the helpdesk role in dev"
  value       = aws_iam_role.helpdesk.name
}

output "helpdesk_role_arn" {
  description = "The ARN of the helpdesk role in dev"
  value       = aws_iam_role.helpdesk.arn
}

output "jeremy_user_name" {
  description = "The name of the Jeremy user in prod"
  value       = aws_iam_user.jeremy.name
}

output "jeremy_user_arn" {
  description = "The ARN of the Jeremy user in prod"
  value       = aws_iam_user.jeremy.arn
}

output "trustsdev_role_name" {
  description = "The name of the trustsdev role in prod"
  value       = aws_iam_role.trustsdev.name
}

output "trustsdev_role_arn" {
  description = "The ARN of the trustsdev role in prod"
  value       = aws_iam_role.trustsdev.arn
}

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
  description = "Name of the scenario-specific starting user in the dev account"
  value       = aws_iam_user.starting_user.name
}

output "starting_user_arn" {
  description = "ARN of the scenario-specific starting user in the dev account"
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
