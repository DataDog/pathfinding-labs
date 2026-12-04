output "starting_sa_email" {
  description = "Email of the starting (attacker) service account. Demo scripts impersonate this SA via --impersonate-service-account; no static key."
  value       = google_service_account.starting_sa.email
}

output "starting_sa_id" {
  description = "Fully qualified resource name of the starting service account"
  value       = google_service_account.starting_sa.name
}

output "deployer_email" {
  description = "Identity that ran terraform apply (auto-detected from ADC); holds serviceAccountTokenCreator on starting_sa."
  value       = data.google_client_openid_userinfo.deployer.email
}

output "target_sa_email" {
  description = "Privileged target (runtime) service account the victim gen1 function runs as; the account whose OAuth token is exfiltrated."
  value       = google_service_account.target_sa.email
}

output "target_sa_id" {
  description = "Fully qualified resource name of the target service account"
  value       = google_service_account.target_sa.name
}

output "build_sa_email" {
  description = "Separate, non-privileged Cloud Build build service account the victim builds as (buildServiceAccount); attacker holds actAs on it."
  value       = google_service_account.build_sa.email
}

output "build_sa_id" {
  description = "Fully qualified resource name of the build service account"
  value       = google_service_account.build_sa.name
}

output "victim_function_name" {
  description = "Name of the pre-deployed victim gen1 Cloud Function the attacker updates."
  value       = google_cloudfunctions_function.victim.name
}

output "flag_secret_id" {
  description = "Secret Manager secret_id holding the CTF flag, readable via secretmanager.versions.access once impersonating target_sa."
  value       = google_secret_manager_secret.flag.secret_id
}

output "flag_secret_name" {
  description = "Fully qualified Secret Manager resource name of the CTF flag secret"
  value       = google_secret_manager_secret.flag.name
}

output "region" {
  description = "GCP region the victim gen1 Cloud Function is deployed into"
  value       = var.region
}

output "attack_path" {
  description = "Human-readable summary of the attack path."
  value       = "starting_sa -> (iam.serviceAccounts.actAs on target_sa AND build_sa + cloudfunctions.functions.update/.sourceCodeSet/.call via minimal custom roles) -> replaces the code of an existing gen1 Cloud Function running as target_sa and built by the minimal build_sa -> invokes it via CallFunction -> exfiltrates target_sa's OAuth token from the metadata server -> (roles/owner) -> Project Admin"
}
