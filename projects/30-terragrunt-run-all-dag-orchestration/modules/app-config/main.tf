variable "bucket_name" { type = string }
variable "topic_name" { type = string }
variable "kms_key_id" { type = string }
variable "app_sa_email" { type = string }
resource "google_storage_bucket_object" "wiring" {
  bucket       = var.bucket_name
  name         = "runtime/topology.json"
  content_type = "application/json"
  content = jsonencode({
    service_account = var.app_sa_email
    kms_key_id      = var.kms_key_id
    topic_name      = var.topic_name
  })
}
output "config_object" { value = google_storage_bucket_object.wiring.self_link }
