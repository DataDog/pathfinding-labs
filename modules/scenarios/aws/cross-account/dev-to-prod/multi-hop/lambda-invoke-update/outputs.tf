output "dev_lambda_invoke_role_name" {
  description = "The name of the dev Lambda invoke role"
  value       = aws_iam_role.dev_lambda_invoke_role.name
}

output "dev_lambda_invoke_role_arn" {
  description = "The ARN of the dev Lambda invoke role"
  value       = aws_iam_role.dev_lambda_invoke_role.arn
}

output "prod_lambda_function_name" {
  description = "The name of the prod Lambda function"
  value       = aws_lambda_function.prod_hello_world.function_name
}

output "prod_lambda_function_arn" {
  description = "The ARN of the prod Lambda function"
  value       = aws_lambda_function.prod_hello_world.arn
}

output "prod_lambda_execution_role_name" {
  description = "The name of the prod Lambda execution role"
  value       = aws_iam_role.prod_lambda_execution_role.name
}

output "prod_lambda_execution_role_arn" {
  description = "The ARN of the prod Lambda execution role"
  value       = aws_iam_role.prod_lambda_execution_role.arn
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
