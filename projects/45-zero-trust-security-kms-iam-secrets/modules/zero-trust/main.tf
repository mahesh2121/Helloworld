variable "project_id" { type = string }
variable "region" { type = string }

resource "google_project_iam_custom_role" "vault_reader" {
  role_id     = "p45ZeroTrustVaultReader"
  title       = "P45 Zero-Trust Vault Reader"
  stage       = "GA"
  permissions = ["storage.objects.get", "storage.objects.list"]
}

resource "google_service_account" "ingestor" {
  account_id   = "p45-zt-ingestor"
  display_name = "Zero-Trust Ingestor (Write-Only)"
}
resource "google_service_account" "auditor" {
  account_id   = "p45-zt-auditor"
  display_name = "Zero-Trust Auditor (Read-Only)"
}

resource "google_kms_key_ring" "zt" {
  name     = "p45-zero-trust-kr"
  location = var.region
  project  = var.project_id
}
resource "google_kms_crypto_key" "envelope" {
  name                       = "p45-envelope-key"
  key_ring                   = google_kms_key_ring.zt.id
  purpose                    = "ENCRYPT_DECRYPT"
  rotation_period            = "2592000s"
  destroy_scheduled_duration = "604800s"
}
resource "google_kms_crypto_key" "attestation" {
  name     = "p45-attestation-signer"
  key_ring = google_kms_key_ring.zt.id
  purpose  = "ASYMMETRIC_SIGN"
  version_template { algorithm = "EC_SIGN_P256_SHA256" }
}

resource "google_storage_bucket" "vault" {
  name                        = "${var.project_id}-p45-zt-vault"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  versioning { enabled = true }
}

resource "google_storage_bucket_iam_member" "ingestor_write" {
  bucket = google_storage_bucket.vault.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_service_account.ingestor.email}"
}
resource "google_storage_bucket_iam_member" "auditor_read" {
  bucket = google_storage_bucket.vault.name
  role   = google_project_iam_custom_role.vault_reader.id
  member = "serviceAccount:${google_service_account.auditor.email}"
}

resource "google_secret_manager_secret" "hmac_key" {
  project   = var.project_id
  secret_id = "p45-zt-hmac-key"
  replication { auto {} }
}
resource "google_secret_manager_secret_iam_member" "ingestor_secret" {
  project   = var.project_id
  secret_id = google_secret_manager_secret.hmac_key.secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.ingestor.email}"
}

output "vault_bucket" { value = google_storage_bucket.vault.name }
output "custom_role_id" { value = google_project_iam_custom_role.vault_reader.id }
output "envelope_key_id" { value = google_kms_crypto_key.envelope.id }
