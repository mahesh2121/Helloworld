variable "project_id" { type = string }
variable "services" { type = list(string) }
variable "oncall_emails" { type = map(string) }

resource "google_storage_bucket" "central_logs" {
  name                        = "${var.project_id}-p46-central-sre-logs"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

resource "google_logging_project_sink" "sev_errors" {
  name                   = "p46-central-error-sink"
  destination            = "storage.googleapis.com/${google_storage_bucket.central_logs.name}"
  filter                 = "severity >= ERROR"
  unique_writer_identity = true
}

resource "google_storage_bucket_iam_member" "sink_writer" {
  bucket = google_storage_bucket.central_logs.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.sev_errors.writer_identity
}

resource "google_monitoring_notification_channel" "teams" {
  for_each     = var.oncall_emails
  display_name = "P46 OnCall - ${each.key}"
  type         = "email"
  labels       = { email_address = each.value }
  user_labels  = { team = each.key }
}

resource "google_logging_metric" "svc_errors" {
  for_each = toset(var.services)
  name     = "p46_${each.key}_errors"
  filter   = "resource.type=\"global\" AND severity>=ERROR AND labels.service=\"${each.key}\""

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

resource "google_monitoring_alert_policy" "svc_burn" {
  for_each              = toset(var.services)
  display_name          = "P46 SLO Error Burn - ${each.key}"
  combiner              = "OR"
  notification_channels = [for c in google_monitoring_notification_channel.teams : c.name]

  conditions {
    display_name = "${each.key} errors > 10/min"
    condition_threshold {
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.svc_errors[each.key].name}\" AND resource.type=\"global\""
      comparison      = "COMPARISON_GT"
      threshold_value = 10
      duration        = "60s"
      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  documentation {
    content = "Service `${each.key}` exceeded error budget burn rate. Check gs://${google_storage_bucket.central_logs.name}."
  }
}

output "alert_policies" { value = { for k, p in google_monitoring_alert_policy.svc_burn : k => p.name } }
