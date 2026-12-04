variable "project_id" { type = string }
variable "env" { type = string }
variable "topic_name" { type = string }
variable "ack_deadline_seconds" { type = number }
variable "labels" { type = map(string) }

resource "google_pubsub_topic" "this" {
  name   = var.topic_name
  labels = var.labels
}

resource "google_pubsub_subscription" "this" {
  name                 = "${var.topic_name}-sub"
  topic                = google_pubsub_topic.this.id
  ack_deadline_seconds = var.ack_deadline_seconds
}

output "topic_name" { value = google_pubsub_topic.this.name }
output "ack_deadline" { value = google_pubsub_subscription.this.ack_deadline_seconds }
