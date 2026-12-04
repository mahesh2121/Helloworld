output "topic_id" {
  value = google_pubsub_topic.this.id
}

output "subscription_names" {
  value = { for k, s in google_pubsub_subscription.subs : k => s.name }
}
