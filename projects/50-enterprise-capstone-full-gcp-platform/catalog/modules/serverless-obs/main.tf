variable "project_id" { type = string }
variable "region" { type = string }
variable "env" { type = string }
variable "app_sa_email" { type = string }
variable "lake_bucket" { type = string }
variable "events_topic_id" { type = string }
variable "sql_connection" { type = string }
variable "alert_email" { type = string }

resource "google_cloud_run_v2_service" "gateway" {
  name                = "p50-${var.env}-gateway"
  location            = var.region
  deletion_protection = false

  template {
    service_account = var.app_sa_email
    containers {
      image = "nginx:latest"
      ports { container_port = 80 }
      env {
        name  = "ENV"
        value = var.env
      }
      env {
        name  = "LAKE_BUCKET"
        value = var.lake_bucket
      }
      env {
        name  = "SQL_CONNECTION"
        value = var.sql_connection
      }
    }
  }
}

resource "google_eventarc_trigger" "events_to_gateway" {
  name            = "p50-${var.env}-events-trigger"
  location        = var.region
  service_account = var.app_sa_email

  matching_criteria {
    attribute = "type"
    value     = "google.cloud.pubsub.topic.v1.messagePublished"
  }
  transport {
    pubsub { topic = var.events_topic_id }
  }
  destination {
    cloud_run_service {
      service = google_cloud_run_v2_service.gateway.name
      region  = var.region
      path    = "/"
    }
  }
}

resource "google_cloud_scheduler_job" "heartbeat" {
  name      = "p50-${var.env}-heartbeat"
  schedule  = "*/15 * * * *"
  time_zone = "UTC"
  region    = var.region
  pubsub_target {
    topic_name = var.events_topic_id
    data       = base64encode(jsonencode({ env = var.env, kind = "heartbeat" }))
  }
}

resource "google_logging_metric" "errors" {
  name   = "p50_${var.env}_gateway_errors"
  filter = "resource.type=\"global\" AND severity>=ERROR"
  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

resource "google_monitoring_notification_channel" "sre" {
  display_name = "P50 ${var.env} SRE Pager"
  type         = "email"
  labels       = { email_address = var.alert_email }
}

resource "google_monitoring_alert_policy" "errors_high" {
  display_name          = "P50 ${var.env} Gateway High Error Rate"
  combiner              = "OR"
  notification_channels = [google_monitoring_notification_channel.sre.name]

  conditions {
    display_name = "Errors > 5/min"
    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.errors.name}\" AND resource.type=\"global\""
      comparison      = "COMPARISON_GT"
      threshold_value = 5
      duration        = "60s"
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }
}

output "gateway_uri" { value = google_cloud_run_v2_service.gateway.uri }
output "alert_policy" { value = google_monitoring_alert_policy.errors_high.name }
