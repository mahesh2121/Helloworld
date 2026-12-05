output "job_name" {
  value = google_cloud_run_v2_job.nightly_reconcile.name
}

output "worker_pool_name" {
  value = google_cloud_run_v2_worker_pool.queue_consumer.name
}
