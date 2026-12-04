output "pubsub_job_id" {
  value = google_cloud_scheduler_job.every_5_min_heartbeat.id
}

output "http_job_id" {
  value = google_cloud_scheduler_job.nightly_webhook.id
}
