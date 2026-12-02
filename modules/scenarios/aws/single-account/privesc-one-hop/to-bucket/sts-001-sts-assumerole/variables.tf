variable "account_id" {
  type = string
}

variable "environment" {
  type    = string
  default = "prod"
}

variable "resource_suffix" {
  type = string
}

variable "flag_value" {
  description = "CTF flag value placed in the target S3 bucket as flag.txt"
  type        = string
  default     = "flag{MISSING}"
}



variable "recon_baseline_policy_arn" {
  description = "ARN of the pl-recon-baseline situational-awareness policy, created by the environment module and passed by the root module (a data-source lookup would resolve during plan, before the environment module has created the policy)"
  type        = string
}
