variable "project_id" { type = string }
resource "google_service_account" "global_app" {
  account_id   = "p37-global-active-app"
  display_name = "P37 Multi-Region Active-Active SA"
}
resource "google_pubsub_topic" "global_events" {
  name = "p37-global-replication-bus"
}
output "sa_email" { value = google_service_account.global_app.email }
output "topic_id" { value = google_pubsub_topic.global_events.id }
