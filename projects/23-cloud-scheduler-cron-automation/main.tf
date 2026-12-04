resource "google_service_account" "scheduler_invoker" {
  account_id   = "p23-scheduler-invoker"
  display_name = "P23 Cloud Scheduler Invoker SA"
}

resource "google_pubsub_topic" "heartbeat" {
  name = "p23-scheduled-heartbeat"
}

resource "google_pubsub_subscription" "heartbeat_sub" {
  name  = "p23-scheduled-heartbeat-sub"
  topic = google_pubsub_topic.heartbeat.id
}

# 1. Pub/Sub Cron Job (floci-gcp background tick actually publishes into local Pub/Sub!)
resource "google_cloud_scheduler_job" "every_5_min_heartbeat" {
  name        = "p23-heartbeat-cron"
  description = "Publishes a periodic reconciliation trigger every 5 minutes."
  schedule    = "*/5 * * * *"
  time_zone   = "UTC"
  region      = var.region

  retry_config {
    retry_count          = 3
    min_backoff_duration = "5s"
    max_backoff_duration = "60s"
  }

  pubsub_target {
    topic_name = google_pubsub_topic.heartbeat.id
    data = base64encode(jsonencode({
      job    = "reconcile"
      source = "cloud-scheduler"
    }))
    attributes = {
      trigger = "cron"
    }
  }
}

# 2. HTTP Webhook Cron Job with OIDC Identity Config
resource "google_cloud_scheduler_job" "nightly_webhook" {
  name             = "p23-nightly-webhook"
  description      = "Triggers an authenticated internal HTTP endpoint nightly."
  schedule         = "0 2 * * *"
  time_zone        = "Asia/Kolkata"
  attempt_deadline = "120s"
  region           = var.region

  http_target {
    http_method = "POST"
    uri         = "http://floci-gcp:4588/_floci-gcp/health"

    oidc_token {
      service_account_email = google_service_account.scheduler_invoker.email
    }
  }
}
