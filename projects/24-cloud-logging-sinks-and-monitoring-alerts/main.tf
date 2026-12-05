# 1. GCS Archive Bucket + Filtered Cloud Logging Sink
resource "google_storage_bucket" "log_archive" {
  name                        = "${var.project_id}-p24-log-archive"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

resource "google_logging_project_sink" "error_archive" {
  name                   = "p24-error-logs-to-gcs"
  destination            = "storage.googleapis.com/${google_storage_bucket.log_archive.name}"
  filter                 = "severity >= ERROR"
  unique_writer_identity = true
}

resource "google_storage_bucket_iam_member" "sink_writer" {
  bucket = google_storage_bucket.log_archive.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.error_archive.writer_identity
}

# 2. Counter & Distribution Log-Based Metrics
resource "google_logging_metric" "api_errors" {
  name   = "p24_api_errors"
  filter = "resource.type=\"global\" AND severity>=ERROR"

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
    labels {
      key = "endpoint"
    }
  }

  label_extractors = {
    endpoint = "EXTRACT(jsonPayload.endpoint)"
  }
}

resource "google_logging_metric" "request_latency_ms" {
  name            = "p24_request_latency_ms"
  filter          = "resource.type=\"global\""
  value_extractor = "EXTRACT(jsonPayload.latency_ms)"

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "DISTRIBUTION"
    unit        = "ms"
  }

  bucket_options {
    linear_buckets {
      num_finite_buckets = 5
      width              = 50
      offset             = 0
    }
  }
}

# 3. Cloud Monitoring Notification Channel + Alert Policy + Uptime Check
resource "google_monitoring_notification_channel" "sre_email" {
  display_name = "P24 SRE Email On-Call"
  type         = "email"

  labels = {
    email_address = var.oncall_email
  }

  user_labels = {
    team = "sre"
  }
}

resource "google_monitoring_alert_policy" "high_error_rate" {
  display_name          = "P24 High API Error Rate"
  combiner              = "OR"
  notification_channels = [google_monitoring_notification_channel.sre_email.name]

  conditions {
    display_name = "API error count > 5/min"

    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.api_errors.name}\" AND resource.type=\"global\""
      comparison      = "COMPARISON_GT"
      threshold_value = 5
      duration        = "60s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  documentation {
    content = "Runbook: Inspect error logs in gs://${google_storage_bucket.log_archive.name} and check recent deployments."
  }

  user_labels = {
    severity = "sev2"
  }
}

resource "google_monitoring_uptime_check_config" "floci_health" {
  display_name = "P24 Floci Health Uptime Probe"
  timeout      = "10s"
  period       = "300s"

  http_check {
    path         = "/_floci-gcp/health"
    port         = 4588
    use_ssl      = false
    validate_ssl = false
  }

  monitored_resource {
    type = "uptime_url"
    labels = {
      project_id = var.project_id
      host       = "floci-gcp"
    }
  }
}
