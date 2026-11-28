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
  description = "GCP region the victim gen1 function (and its source bucket) is deployed into"
  type        = string
}

variable "flag_value" {
  description = "CTF flag value injected at deploy time"
  type        = string
  default     = "flag{MISSING}"
}
