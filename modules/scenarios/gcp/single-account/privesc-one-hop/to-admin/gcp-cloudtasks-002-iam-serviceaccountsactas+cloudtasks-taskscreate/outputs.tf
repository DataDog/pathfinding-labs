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
  description = "Email of the privileged target service account the malicious Cloud Tasks task runs as"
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
  description = "GCP region the pre-created Cloud Tasks queue lives in"
  value       = var.region
}

output "queue_name" {
  description = "Short name of the pre-created Cloud Tasks queue the starting SA can enqueue tasks on (queue-scoped cloudtasks.tasks.create). The demo targets this existing queue instead of creating one."
  value       = google_cloud_tasks_queue.target_queue.name
}

output "attack_path" {
  description = "Human-readable summary of the attack path"
  value       = "starting_sa -> (iam.serviceAccounts.actAs on target_sa + cloudtasks.tasks.create granted on the EXISTING queue ${google_cloud_tasks_queue.target_queue.name} via minimal custom roles; no cloudtasks.queues.create) -> enqueues an HTTP task on the existing queue targeting cloudresourcemanager.googleapis.com/v1/projects/PROJECT_ID:setIamPolicy, running as target_sa via oauthToken -> task dispatches and calls setIamPolicy to grant starting_sa roles/owner -> starting_sa reads flag using its own newly-elevated credentials"
}

output "flag_secret_id" {
  description = "Secret Manager secret_id holding the CTF flag, readable via secretmanager.versions.access once acting as starting_sa (after IAM mutation grants it roles/owner)"
  value       = google_secret_manager_secret.flag.secret_id
}

output "flag_secret_name" {
  description = "Fully qualified Secret Manager resource name of the CTF flag secret"
  value       = google_secret_manager_secret.flag.name
}
