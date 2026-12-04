output "dataset_id" {
  value = google_bigquery_dataset.analytics.dataset_id
}

output "table_full_id" {
  value = "${var.project_id}.${google_bigquery_dataset.analytics.dataset_id}.${google_bigquery_table.clickstream_events.table_id}"
}
