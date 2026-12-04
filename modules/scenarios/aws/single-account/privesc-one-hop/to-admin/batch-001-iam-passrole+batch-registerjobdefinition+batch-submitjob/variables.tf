variable "account_id" {
  description = "AWS Account ID for the prod environment"
  type        = string
}

variable "environment" {
  description = "Environment name (prod)"
  type        = string
  default     = "prod"
}

variable "resource_suffix" {
  description = "Random suffix for globally unique resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for scenario resources"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for scenario resources"
  type        = string
}

variable "batch_service_linked_role_id" {
  description = "ID of the AWS Batch service-linked role (for dependency ordering)"
  type        = string
}

variable "flag_value" {
  description = "CTF flag value stored in SSM Parameter Store. Set via plabs flags (loaded from flags.default.yaml or a vendor override file). Defaults to flag{MISSING} so the module is deployable in isolation."
  type        = string
  default     = "flag{MISSING}"
}


variable "recon_baseline_policy_arn" {
  description = "ARN of the pl-recon-baseline situational-awareness policy, created by the environment module and passed by the root module (a data-source lookup would resolve during plan, before the environment module has created the policy)"
  type        = string
}
