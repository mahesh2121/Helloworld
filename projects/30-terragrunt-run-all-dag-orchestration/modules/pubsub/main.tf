variable "app_sa_email" { type = string }
resource "google_pubsub_topic" "this" { name = "p30-dag-events" }
resource "google_pubsub_subscription" "this" {
  name  = "p30-dag-events-sub"
  topic = google_pubsub_topic.this.id
}
resource "google_pubsub_topic_iam_member" "pub" {
  topic  = google_pubsub_topic.this.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${var.app_sa_email}"
}
output "topic_name" { value = google_pubsub_topic.this.name }
