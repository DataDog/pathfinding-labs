variable "project_id" {
  description = "GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name (prod, dev, ops)"
  type        = string
  default     = "prod"
}

variable "resource_suffix" {
  description = "Random suffix for globally unique resources"
  type        = string
}

variable "region" {
  description = "GCP region the attacker deploys the gen1 function into (used by the demo, not by Terraform)"
  type        = string
}

variable "flag_value" {
  description = "CTF flag value injected at deploy time"
  type        = string
  default     = "flag{MISSING}"
}
