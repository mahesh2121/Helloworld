variable "project_id" { type = string }

resource "google_bigquery_dataset" "lakehouse" {
  dataset_id                 = "p43_lakehouse_gold"
  friendly_name              = "P43 Medallion Gold Warehouse"
  location                   = "US"
  delete_contents_on_destroy = true
}

resource "google_bigquery_table" "daily_revenue" {
  dataset_id               = google_bigquery_dataset.lakehouse.dataset_id
  table_id                 = "daily_revenue"
  deletion_protection      = false
  require_partition_filter = true
  clustering               = ["region", "product_category"]

  time_partitioning {
    type  = "DAY"
    field = "event_ts"
  }

  schema = jsonencode([
    { name = "event_ts", type = "TIMESTAMP", mode = "REQUIRED" },
    { name = "region", type = "STRING", mode = "REQUIRED" },
    { name = "product_category", type = "STRING", mode = "REQUIRED" },
    { name = "gross_usd", type = "FLOAT64", mode = "REQUIRED" }
  ])
}

output "dataset_id" { value = google_bigquery_dataset.lakehouse.dataset_id }
output "table_id" { value = google_bigquery_table.daily_revenue.table_id }
