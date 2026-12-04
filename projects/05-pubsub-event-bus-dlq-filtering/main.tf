resource "google_service_account" "publisher" {
  account_id   = "p05-events-publisher"
  display_name = "P05 PubSub Publisher"
}

resource "google_service_account" "subscriber" {
  account_id   = "p05-events-subscriber"
  display_name = "P05 PubSub Subscriber"
}

# Primary domain event bus topic
resource "google_pubsub_topic" "orders" {
  name                       = "p05-orders-events"
  message_retention_duration = "86400s"

  labels = {
    domain     = "orders"
    managed_by = "terraform"
  }
}

# Dead-Letter Queue (DLQ) topic for poison-pill messages
resource "google_pubsub_topic" "orders_dlq" {
  name                       = "p05-orders-events-dlq"
  message_retention_duration = "604800s"

  labels = {
    domain     = "orders"
    role       = "dlq"
    managed_by = "terraform"
  }
}

# Main pull subscription with DLQ + retry backoff
resource "google_pubsub_subscription" "orders_worker" {
  name                       = "p05-orders-worker-sub"
  topic                      = google_pubsub_topic.orders.id
  ack_deadline_seconds       = var.ack_deadline_seconds
  message_retention_duration = "172800s"
  retain_acked_messages      = false

  expiration_policy {
    ttl = "" # Never expire subscription due to inactivity
  }

  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "300s"
  }

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.orders_dlq.id
    max_delivery_attempts = 5
  }
}

# Filtered subscription receiving ONLY high-priority events
resource "google_pubsub_subscription" "orders_priority" {
  name                 = "p05-orders-priority-sub"
  topic                = google_pubsub_topic.orders.id
  ack_deadline_seconds = 20
  filter               = "attributes.priority = \"high\""
}

# DLQ audit subscription
resource "google_pubsub_subscription" "orders_dlq_audit" {
  name                 = "p05-orders-dlq-audit-sub"
  topic                = google_pubsub_topic.orders_dlq.id
  ack_deadline_seconds = 60
}

# Multiple IAM members on the same topic exercise read-modify-write IAM merging
resource "google_pubsub_topic_iam_member" "publisher" {
  topic  = google_pubsub_topic.orders.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${google_service_account.publisher.email}"
}

resource "google_pubsub_topic_iam_member" "viewer" {
  topic  = google_pubsub_topic.orders.name
  role   = "roles/pubsub.viewer"
  member = "serviceAccount:${google_service_account.subscriber.email}"
}

resource "google_pubsub_subscription_iam_member" "worker_sub" {
  subscription = google_pubsub_subscription.orders_worker.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.subscriber.email}"
}
