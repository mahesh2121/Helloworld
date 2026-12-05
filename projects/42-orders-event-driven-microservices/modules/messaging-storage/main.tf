variable "project_id" { type = string }
variable "api_sa_email" { type = string }

resource "google_storage_bucket" "receipts" {
  name                        = "${var.project_id}-p42-order-receipts"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}
resource "google_pubsub_topic" "orders" {
  name = "p42-orders-placed"
}
resource "google_pubsub_subscription" "fulfillment" {
  name                 = "p42-orders-fulfillment-sub"
  topic                = google_pubsub_topic.orders.id
  ack_deadline_seconds = 30
}
resource "google_storage_bucket_iam_member" "api_receipts" {
  bucket = google_storage_bucket.receipts.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.api_sa_email}"
}
resource "google_pubsub_topic_iam_member" "api_pub" {
  topic  = google_pubsub_topic.orders.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${var.api_sa_email}"
}

output "receipts_bucket" { value = google_storage_bucket.receipts.name }
output "orders_topic_id" { value = google_pubsub_topic.orders.id }
