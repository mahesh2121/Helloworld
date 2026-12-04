resource "google_storage_bucket" "orders" {
  name                        = "${var.project_id}-p28-${var.env}-orders"
  location                    = "US"
  force_destroy               = var.allow_force_destroy
  uniform_bucket_level_access = true

  versioning {
    enabled = var.versioning_enabled
  }

  lifecycle_rule {
    condition { age = var.retention_days }
    action { type = "Delete" }
  }

  labels = { env = var.env, app = "orders" }
}

resource "google_pubsub_topic" "orders" {
  name   = "p28-${var.env}-orders"
  labels = { env = var.env }
}

resource "google_pubsub_subscription" "orders_sub" {
  name                 = "p28-${var.env}-orders-sub"
  topic                = google_pubsub_topic.orders.id
  ack_deadline_seconds = var.ack_deadline
}
