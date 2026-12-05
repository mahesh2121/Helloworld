output "key_ring_id" {
  value = google_kms_key_ring.platform.id
}

output "data_cmek_id" {
  value = google_kms_crypto_key.data_cmek.id
}

output "token_signer_id" {
  value = google_kms_crypto_key.token_signer.id
}
