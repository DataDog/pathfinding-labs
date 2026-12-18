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
  description = "Random suffix appended to globally unique resource names (GCS bucket names) to avoid collisions across deployments"
  type        = string
}

variable "region" {
  description = "GCP region / Infrastructure Manager location the demo creates the deployment in (e.g. us-central1)"
  type        = string
}

variable "flag_value" {
  description = "CTF flag value stored in the Secret Manager secret. Set via scenario_flags in the root module."
  type        = string
  default     = "flag{MISSING}"
}
