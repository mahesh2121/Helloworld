resource "google_service_account" "app_runtime" {
  account_id   = "p06-app-runtime"
  display_name = "P06 Application Runtime SA"
}

locals {
  secrets = {
    "p06-db-password" = {
      value = var.db_password
      tier  = "database"
    }
    "p06-api-signing-key" = {
      value = var.api_signing_key
      tier  = "webhook"
    }
  }
}

resource "google_secret_manager_secret" "app" {
  for_each = local.secrets

  project   = var.project_id
  secret_id = each.key

  replication {
    auto {}
  }

  labels = {
    tier       = each.value.tier
    managed_by = "terraform"
  }
}

resource "google_secret_manager_secret_version" "initial" {
  for_each = local.secrets

  secret      = google_secret_manager_secret.app[each.key].id
  secret_data = each.value.value
}

# Secret-scoped IAM (NEVER grant roles/secretmanager.secretAccessor at project level!)
resource "google_secret_manager_secret_iam_member" "runtime_access" {
  for_each = local.secrets

  project   = var.project_id
  secret_id = google_secret_manager_secret.app[each.key].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.app_runtime.email}"
}
