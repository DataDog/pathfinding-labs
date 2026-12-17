variable "project_id" {
  description = "GCP project ID to deploy the scenario into"
  type        = string
}

variable "environment" {
  description = "Environment name (prod, dev, operations)"
  type        = string
  default     = "prod"
}

variable "resource_suffix" {
  description = "Random suffix appended to globally unique resource names to avoid collisions across deployments"
  type        = string
}

variable "region" {
  description = "GCP region the existing target Compute Engine VM lives in (e.g. us-central1). The VM is placed in '<region>-a'."
  type        = string
}

variable "flag_value" {
  description = "CTF flag value stored in the Secret Manager secret. Set via scenario_flags in the root module."
  type        = string
  default     = "flag{MISSING}"
}
