variable "region" { type = string }
variable "dataset_id" { type = string }
variable "bronze_bucket" { type = string }

resource "google_pubsub_topic" "etl_trigger" {
  name = "p43-lakehouse-etl-trigger"
}
resource "google_cloud_scheduler_job" "hourly_ingest" {
  name      = "p43-hourly-lakehouse-etl"
  schedule  = "0 * * * *"
  time_zone = "UTC"
  region    = var.region

  pubsub_target {
    topic_name = google_pubsub_topic.etl_trigger.id
    data = base64encode(jsonencode({
      source_bucket = var.bronze_bucket
      target_bq     = var.dataset_id
    }))
  }
}

output "scheduler_job" { value = google_cloud_scheduler_job.hourly_ingest.name }
