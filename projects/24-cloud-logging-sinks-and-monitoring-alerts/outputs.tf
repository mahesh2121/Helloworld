output "sink_writer_identity" {
  value = google_logging_project_sink.error_archive.writer_identity
}

output "alert_policy_name" {
  value = google_monitoring_alert_policy.high_error_rate.name
}

output "uptime_check_id" {
  value = google_monitoring_uptime_check_config.floci_health.uptime_check_id
}
