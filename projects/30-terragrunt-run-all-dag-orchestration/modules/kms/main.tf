variable "project_id" { type = string }
variable "region" { type = string }
variable "app_sa_email" { type = string }
resource "google_kms_key_ring" "this" {
  name     = "p30-dag-keyring"
  location = var.region
  project  = var.project_id
}
resource "google_kms_crypto_key" "this" {
  name     = "p30-dag-key"
  key_ring = google_kms_key_ring.this.id
  purpose  = "ENCRYPT_DECRYPT"
}
resource "google_kms_crypto_key_iam_member" "app" {
  crypto_key_id = google_kms_crypto_key.this.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${var.app_sa_email}"
}
output "key_id" { value = google_kms_crypto_key.this.id }
