output "orders_topic_id" {
  value = google_pubsub_topic.orders.id
}

output "dlq_topic_id" {
  value = google_pubsub_topic.orders_dlq.id
}

output "subscriptions" {
  value = {
    worker   = google_pubsub_subscription.orders_worker.name
    priority = google_pubsub_subscription.orders_priority.name
    dlq      = google_pubsub_subscription.orders_dlq_audit.name
  }
}
