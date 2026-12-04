variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "environment" {
  description = "Environment name (prod, dev, operations)"
  type        = string
  default     = "prod"
}

variable "resource_suffix" {
  description = "Random suffix for globally unique resources"
  type        = string
}

variable "attacker_account_id" {
  description = "Attacker account ID (for attacker-side resource naming in ECR repo)"
  type        = string
}

variable "attacker_account_aws_profile" {
  description = "AWS profile name for the attacker account (used when building and pushing the container image to attacker ECR). Defaults to empty string which uses ambient credentials."
  type        = string
  default     = ""
}

variable "flag_value" {
  description = "CTF flag value stored in the scenario's flag resource. Populated by plabs from flags.default.yaml (or a vendor override). Defaults to flag{MISSING} so the module is deployable in isolation."
  type        = string
  default     = "flag{MISSING}"
}


variable "recon_baseline_policy_arn" {
  description = "ARN of the pl-recon-baseline situational-awareness policy, created by the environment module and passed by the root module (a data-source lookup would resolve during plan, before the environment module has created the policy)"
  type        = string
}
