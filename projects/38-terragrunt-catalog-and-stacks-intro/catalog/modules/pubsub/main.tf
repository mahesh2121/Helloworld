variable "project_id" { type = string }
variable "topic_name" { type = string }
variable "subscriber_email" { type = string }

resource "google_pubsub_topic" "this" {
  name = var.topic_name
}

resource "google_pubsub_subscription" "this" {
  name  = "${var.topic_name}-sub"
  topic = google_pubsub_topic.this.id
}

resource "google_pubsub_subscription_iam_member" "sub" {
  subscription = google_pubsub_subscription.this.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${var.subscriber_email}"
}

output "topic_id" { value = google_pubsub_topic.this.id }
