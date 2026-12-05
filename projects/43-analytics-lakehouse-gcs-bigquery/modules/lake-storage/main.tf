variable "project_id" { type = string }
variable "region" { type = string }

resource "google_kms_key_ring" "lake" {
  name     = "p43-lakehouse-kr"
  location = var.region
  project  = var.project_id
}
resource "google_kms_crypto_key" "lake" {
  name            = "p43-lakehouse-cmek"
  key_ring        = google_kms_key_ring.lake.id
  purpose         = "ENCRYPT_DECRYPT"
  rotation_period = "7776000s"
}
resource "google_storage_bucket" "zones" {
  for_each                    = toset(["bronze-raw", "silver-clean", "gold-curated"])
  name                        = "${var.project_id}-p43-${each.key}"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  labels                      = { medallion = each.key }
}

output "kms_key_id" { value = google_kms_crypto_key.lake.id }
output "buckets" { value = { for k, b in google_storage_bucket.zones : k => b.name } }
