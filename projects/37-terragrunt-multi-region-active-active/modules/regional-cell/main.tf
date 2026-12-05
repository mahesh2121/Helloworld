variable "project_id" { type = string }
variable "region" { type = string }
variable "gcs_location" { type = string }
variable "sa_email" { type = string }
variable "global_topic_id" { type = string }

resource "google_storage_bucket" "cell_data" {
  name                        = "${var.project_id}-p37-${var.region}-cell"
  location                    = var.gcs_location
  force_destroy               = true
  uniform_bucket_level_access = true
  labels                      = { region = var.region, cell = "active" }
}

resource "google_kms_key_ring" "cell_kr" {
  name     = "p37-${var.region}-kr"
  location = var.region
  project  = var.project_id
}

resource "google_kms_crypto_key" "cell_key" {
  name     = "p37-${var.region}-key"
  key_ring = google_kms_key_ring.cell_kr.id
  purpose  = "ENCRYPT_DECRYPT"
}

resource "google_pubsub_subscription" "cell_consumer" {
  name  = "p37-${var.region}-consumer-sub"
  topic = var.global_topic_id
}

resource "google_storage_bucket_iam_member" "cell_rw" {
  bucket = google_storage_bucket.cell_data.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.sa_email}"
}

output "cell_bucket" { value = google_storage_bucket.cell_data.name }
output "cell_kms_key" { value = google_kms_crypto_key.cell_key.id }
