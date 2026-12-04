variable "project_id" { type = string }
variable "region" { type = string }
variable "env" { type = string }

resource "google_project_service" "core_apis" {
  for_each = toset([
    "storage.googleapis.com",
    "pubsub.googleapis.com",
    "secretmanager.googleapis.com",
    "cloudkms.googleapis.com",
    "run.googleapis.com",
    "sqladmin.googleapis.com",
    "bigquery.googleapis.com",
    "compute.googleapis.com",
    "container.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
  ])
  project            = var.project_id
  service            = each.key
  disable_on_destroy = false
}

resource "google_service_account" "platform_app" {
  account_id   = "p50-${var.env}-app"
  display_name = "P50 Capstone ${var.env} App SA"
}

resource "google_kms_key_ring" "main" {
  name     = "p50-${var.env}-kr"
  location = var.region
  project  = var.project_id
}

resource "google_kms_crypto_key" "cmek" {
  name                       = "p50-${var.env}-cmek"
  key_ring                   = google_kms_key_ring.main.id
  purpose                    = "ENCRYPT_DECRYPT"
  rotation_period            = "7776000s"
  destroy_scheduled_duration = "604800s"
}

resource "google_secret_manager_secret" "db_secret" {
  project   = var.project_id
  secret_id = "p50-${var.env}-db-secret"
  replication { auto {} }
}

resource "google_secret_manager_secret_version" "db_secret_v1" {
  secret      = google_secret_manager_secret.db_secret.id
  secret_data = "capstone-${var.env}-db-pass-2026"
}

resource "google_secret_manager_secret_iam_member" "app_secret_read" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.db_secret.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.platform_app.email}"
}

output "app_sa_email" { value = google_service_account.platform_app.email }
output "kms_key_id" { value = google_kms_crypto_key.cmek.id }
output "db_secret_id" { value = google_secret_manager_secret.db_secret.id }
