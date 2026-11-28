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
  description = "Email of the privileged target service account the victim Cloud Scheduler job runs as"
  value       = google_service_account.target_sa.email
}

output "target_sa_id" {
  description = "Fully qualified resource name of the privileged target service account"
  value       = google_service_account.target_sa.name
}

output "project_id" {
  description = "GCP project ID the scenario resources live in"
  value       = var.project_id
}

output "region" {
  description = "GCP region Cloud Scheduler jobs are deployed in"
  value       = var.region
}

output "victim_job_name" {
  description = "Name of the existing victim Cloud Scheduler job that the attacker will update to call setIamPolicy"
  value       = google_cloud_scheduler_job.victim_job.name
}

output "attack_path" {
  description = "Human-readable summary of the attack path"
  value       = "starting_sa -> (iam.serviceAccounts.actAs on target_sa + cloudscheduler.jobs.{get,update} via minimal custom roles) -> reads victim Cloud Scheduler job (runs as target_sa) -> updates its httpTarget to call setIamPolicy to grant starting_sa roles/owner -> force-runs the job -> starting_sa reads flag using its own newly-elevated credentials"
}

output "flag_secret_id" {
  description = "Secret Manager secret_id holding the CTF flag, readable via secretmanager.versions.access once starting_sa has roles/owner"
  value       = google_secret_manager_secret.flag.secret_id
}

output "flag_secret_name" {
  description = "Fully qualified Secret Manager resource name of the CTF flag secret"
  value       = google_secret_manager_secret.flag.name
}
