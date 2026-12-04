variable "project_id" { type = string }
variable "region" { type = string }

resource "google_service_account" "orders_api" {
  account_id   = "p42-orders-api"
  display_name = "P42 Orders API SA"
}
resource "google_kms_key_ring" "orders" {
  name     = "p42-orders-kr"
  location = var.region
  project  = var.project_id
}
resource "google_kms_crypto_key" "orders" {
  name            = "p42-orders-cmek"
  key_ring        = google_kms_key_ring.orders.id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = "7776000s"
}
resource "google_secret_manager_secret" "db_pass" {
  project   = var.project_id
  secret_id = "p42-orders-db-password"
  replication { auto {} }
}
resource "google_secret_manager_secret_version" "db_pass_v1" {
  secret      = google_secret_manager_secret.db_pass.id
  secret_data = "floci-orders-pg-2026"
}
resource "google_secret_manager_secret_iam_member" "api_read" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.db_pass.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.orders_api.email}"
}

output "api_sa_email" { value = google_service_account.orders_api.email }
output "kms_key_id" { value = google_kms_crypto_key.orders.id }
output "db_secret_id" { value = google_secret_manager_secret.db_pass.id }
