output "starting_sa_email" {
  description = "Email of the starting service account for this attack path. Demo scripts impersonate this SA using '--impersonate-service-account' — no static key required."
  value       = google_service_account.starting_sa.email
}

output "starting_sa_id" {
  description = "Fully qualified resource name of the starting service account"
  value       = google_service_account.starting_sa.name
}

output "deployer_email" {
  description = "Email of the identity that ran terraform apply (auto-detected from ADC). This identity holds serviceAccountTokenCreator on starting_sa."
  value       = data.google_client_openid_userinfo.deployer.email
}

output "target_sa_email" {
  description = "Email of the privileged target service account that the Infrastructure Manager deployment runs its Terraform as"
  value       = google_service_account.target_sa.email
}

output "target_sa_id" {
  description = "Fully qualified resource name of the privileged target service account"
  value       = google_service_account.target_sa.name
}

output "project_id" {
  description = "GCP project ID the scenario resources live in (the demo needs it for gcloud infra-manager deployments apply)"
  value       = var.project_id
}

output "region" {
  description = "GCP region the demo creates the Infrastructure Manager deployment in"
  value       = var.region
}

output "attack_path" {
  description = "Human-readable summary of the attack path"
  value       = "starting_sa -> (iam.serviceAccounts.actAs on target_sa + config.deployments.create via minimal custom roles) -> creates an Infrastructure Manager deployment running attacker-staged Terraform in a Cloud Build container as target_sa -> a local-exec provisioner reads target_sa's OAuth token from the Cloud Build metadata endpoint and calls cloudresourcemanager.googleapis.com projects.setIamPolicy as target_sa to grant starting_sa roles/owner -> starting_sa reads flag using its own newly-elevated credentials"
}

output "flag_secret_id" {
  description = "Secret Manager secret_id holding the CTF flag, readable via secretmanager.versions.access once acting as starting_sa (after the on-container IAM mutation grants it roles/owner)"
  value       = google_secret_manager_secret.flag.secret_id
}

output "flag_secret_name" {
  description = "Fully qualified Secret Manager resource name of the CTF flag secret"
  value       = google_secret_manager_secret.flag.name
}

output "source_bucket" {
  description = "Name of the GCS bucket the demo stages the malicious Terraform configuration in (the IM deployment's gitSource/storageSource)"
  value       = google_storage_bucket.source.name
}

output "artifacts_bucket" {
  description = "Name of the GCS bucket Infrastructure Manager writes deployment artifacts/state to (target_sa holds roles/storage.admin on it)"
  value       = google_storage_bucket.artifacts.name
}

output "im_location" {
  description = "Infrastructure Manager location (region) the demo creates the deployment in"
  value       = var.region
}
