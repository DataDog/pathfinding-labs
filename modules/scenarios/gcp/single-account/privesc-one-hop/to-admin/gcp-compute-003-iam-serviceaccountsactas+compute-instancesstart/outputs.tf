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
  description = "Email of the privileged target service account attached to the pre-created stopped VM"
  value       = google_service_account.target_sa.email
}

output "target_sa_id" {
  description = "Fully qualified resource name of the privileged target service account"
  value       = google_service_account.target_sa.name
}

output "target_vm_name" {
  description = "Name of the pre-created stopped (TERMINATED) Compute Engine VM the attacker injects a startup script into and starts"
  value       = google_compute_instance.target_vm.name
}

output "project_id" {
  description = "GCP project ID the scenario resources live in"
  value       = var.project_id
}

output "region" {
  description = "GCP region the pre-created stopped Compute Engine VM lives in"
  value       = var.region
}

output "zone" {
  description = "Deterministic GCE zone the stopped target VM lives in (region + '-a')"
  value       = "${var.region}-a"
}

output "attack_path" {
  description = "Human-readable summary of the attack path"
  value       = "starting_sa -> (iam.serviceAccounts.actAs on target_sa + compute.instances.setMetadata and compute.instances.start on the existing stopped VM, via minimal custom roles) -> injects a startup script into the stopped VM's metadata and starts it -> on boot the script reads target_sa's OAuth token from the GCE metadata endpoint and calls cloudresourcemanager.googleapis.com projects.setIamPolicy as target_sa to grant starting_sa roles/owner -> starting_sa reads flag using its own newly-elevated credentials"
}

output "flag_secret_id" {
  description = "Secret Manager secret_id holding the CTF flag, readable via secretmanager.versions.access once acting as starting_sa (after the on-VM IAM mutation grants it roles/owner)"
  value       = google_secret_manager_secret.flag.secret_id
}

output "flag_secret_name" {
  description = "Fully qualified Secret Manager resource name of the CTF flag secret"
  value       = google_secret_manager_secret.flag.name
}
