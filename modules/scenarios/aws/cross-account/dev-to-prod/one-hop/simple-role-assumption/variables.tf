variable "dev_account_id" {
  description = "AWS Dev Account ID"
  type        = string
}

variable "prod_account_id" {
  description = "AWS Prod Account ID"
  type        = string
}

variable "environment" {
  description = "Environment name (cross-account)"
  type        = string
  default     = "cross-account"
}

variable "resource_suffix" {
  description = "Random suffix for globally unique resources"
  type        = string
}

variable "flag_value" {
  description = "CTF flag value stored in SSM Parameter Store after gaining admin access in prod"
  type        = string
  default     = "flag{MISSING}"
}


variable "recon_baseline_policy_arn" {
  description = "ARN of the pl-recon-baseline situational-awareness policy, created by the environment module and passed by the root module (a data-source lookup would resolve during plan, before the environment module has created the policy)"
  type        = string
}
