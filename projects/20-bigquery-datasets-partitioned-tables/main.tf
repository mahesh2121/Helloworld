resource "google_bigquery_dataset" "analytics" {
  dataset_id                      = "p20_commerce_analytics"
  friendly_name                   = "Project 20 Commerce Analytics"
  description                     = "Partitioned and clustered event warehouse on local floci-gcp."
  location                        = "US"
  default_table_expiration_ms     = 7200000
  default_partition_expiration_ms = 86400000
  default_collation               = "und:ci"
  delete_contents_on_destroy      = true

  labels = {
    domain     = "analytics"
    managed_by = "terraform"
  }
}

resource "google_bigquery_table" "clickstream_events" {
  dataset_id               = google_bigquery_dataset.analytics.dataset_id
  table_id                 = "clickstream_events"
  deletion_protection      = false
  description              = "Daily time-partitioned clickstream table clustered by tenant and event type."
  require_partition_filter = true
  clustering               = ["tenant_id", "event_type"]

  time_partitioning {
    type  = "DAY"
    field = "occurred_at"
  }

  schema = file("${path.module}/schemas/clickstream_events.json")

  labels = {
    tier = "gold"
  }
}
