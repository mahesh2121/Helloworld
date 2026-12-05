resource "google_service_account" "crypto_app" {
  account_id   = "p07-crypto-app"
  display_name = "P07 KMS Crypto App SA"
}

resource "google_kms_key_ring" "platform" {
  name     = "p07-platform-keyring"
  location = var.region
  project  = var.project_id
}

# 1. Symmetric AES-256-GCM CMEK with 90-day rotation & 7-day destroy window
resource "google_kms_crypto_key" "data_cmek" {
  name                       = "p07-data-cmek"
  key_ring                   = google_kms_key_ring.platform.id
  purpose                    = "ENCRYPT_DECRYPT"
  rotation_period            = "7776000s" # 90 days
  destroy_scheduled_duration = "604800s"  # 7 days (immutable!)

  version_template {
    algorithm = "GOOGLE_SYMMETRIC_ENCRYPTION"
  }

  labels = {
    usage      = "cmek"
    managed_by = "terraform"
  }
}

# 2. Asymmetric ECDSA P-256 signing key (no rotation_period allowed for asymmetric keys!)
resource "google_kms_crypto_key" "token_signer" {
  name                       = "p07-token-signer"
  key_ring                   = google_kms_key_ring.platform.id
  purpose                    = "ASYMMETRIC_SIGN"
  destroy_scheduled_duration = "604800s"

  version_template {
    algorithm = "EC_SIGN_P256_SHA256"
  }

  labels = {
    usage      = "jwt-signing"
    managed_by = "terraform"
  }
}

resource "google_kms_crypto_key_iam_member" "encrypter_decrypter" {
  crypto_key_id = google_kms_crypto_key.data_cmek.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.crypto_app.email}"
}
