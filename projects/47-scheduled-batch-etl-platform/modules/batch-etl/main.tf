variable "project_id" { type = string }
variable "region" { type = string }

resource "google_service_account" "etl" {
  account_id   = "p47-batch-etl-sa"
  display_name = "P47 Batch ETL Runner SA"
}

resource "google_pubsub_topic" "dispatch" {
  name = "p47-etl-dispatch"
}

resource "google_cloud_scheduler_job" "nightly" {
  name      = "p47-nightly-etl-cron"
  schedule  = "0 3 * * *"
  time_zone = "UTC"
  region    = var.region

  pubsub_target {
    topic_name = google_pubsub_topic.dispatch.id
    data       = base64encode(jsonencode({ pipeline = "nightly-etl" }))
  }
}

resource "google_cloud_run_v2_job" "etl_job" {
  name                = "p47-etl-transformer"
  location            = var.region
  deletion_protection = false

  template {
    task_count = 3
    template {
      service_account = google_service_account.etl.email
      max_retries     = 2
      timeout         = "300s"
      containers {
        image   = "busybox:latest"
        command = ["sh", "-c"]
        args    = ["echo Processing ETL shard $CLOUD_RUN_TASK_INDEX"]
      }
    }
  }
}

resource "google_cloud_run_v2_worker_pool" "dlq_replay" {
  name                = "p47-etl-dlq-worker"
  location            = var.region
  deletion_protection = false

  scaling { manual_instance_count = 1 }

  template {
    service_account = google_service_account.etl.email
    containers {
      image   = "busybox:latest"
      command = ["sh", "-c"]
      args    = ["trap 'exit 0' TERM; while true; do sleep 10; done"]
    }
  }
}

resource "google_bigquery_dataset" "etl_out" {
  dataset_id                 = "p47_etl_output"
  location                   = "US"
  delete_contents_on_destroy = true
}

output "job_name" { value = google_cloud_run_v2_job.etl_job.name }
output "worker_pool_name" { value = google_cloud_run_v2_worker_pool.dlq_replay.name }
output "output_dataset" { value = google_bigquery_dataset.etl_out.dataset_id }
