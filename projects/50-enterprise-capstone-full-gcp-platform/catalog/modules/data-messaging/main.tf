variable "project_id" { type = string }
variable "region" { type = string }
variable "env" { type = string }
variable "app_sa_email" { type = string }

resource "google_storage_bucket" "lake" {
  name                        = "${var.project_id}-p50-${var.env}-lake"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  versioning { enabled = true }
}

resource "google_pubsub_topic" "events" {
  name = "p50-${var.env}-platform-events"
}

resource "google_pubsub_subscription" "events_sub" {
  name  = "p50-${var.env}-platform-events-sub"
  topic = google_pubsub_topic.events.id
}

resource "google_sql_database_instance" "pg" {
  name                = "p50-${var.env}-pg"
  project             = var.project_id
  region              = var.region
  database_version    = "POSTGRES_18"
  deletion_protection = false
  settings { tier = "db-custom-1-3840" }
}

resource "google_sql_database" "appdb" {
  name     = "platform"
  project  = var.project_id
  instance = google_sql_database_instance.pg.name
}

resource "google_bigquery_dataset" "warehouse" {
  dataset_id                 = "p50_${var.env}_analytics"
  location                   = "US"
  delete_contents_on_destroy = true
}

resource "google_bigquery_table" "events" {
  dataset_id               = google_bigquery_dataset.warehouse.dataset_id
  table_id                 = "events"
  deletion_protection      = false
  require_partition_filter = true
  clustering               = ["service"]
  time_partitioning {
    type  = "DAY"
    field = "ts"
  }
  schema = jsonencode([
    { name = "ts", type = "TIMESTAMP", mode = "REQUIRED" },
    { name = "service", type = "STRING", mode = "REQUIRED" },
    { name = "payload", type = "STRING", mode = "NULLABLE" }
  ])
}

resource "google_storage_bucket_iam_member" "app_lake" {
  bucket = google_storage_bucket.lake.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.app_sa_email}"
}

output "lake_bucket" { value = google_storage_bucket.lake.name }
output "events_topic_id" { value = google_pubsub_topic.events.id }
output "sql_connection" { value = google_sql_database_instance.pg.connection_name }
output "bq_dataset" { value = google_bigquery_dataset.warehouse.dataset_id }
