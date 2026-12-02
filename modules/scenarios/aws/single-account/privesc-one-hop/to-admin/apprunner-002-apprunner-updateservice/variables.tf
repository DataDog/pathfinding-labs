variable "account_id" {
  description = "The AWS account ID where resources will be created"
  type        = string
}

variable "environment" {
  description = "Environment name (prod, dev, ops)"
  type        = string
  default     = "prod"
}

variable "resource_suffix" {
  description = "Random suffix for globally namespaced resources to prevent conflicts"
  type        = string
}

variable "apprunner_service_linked_role_id" {
  description = "ID of the App Runner service-linked role (for dependency ordering)"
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
