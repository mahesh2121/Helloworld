variable "project_id" { type = string }
variable "env" { type = string }

resource "google_storage_bucket" "lake" {
  name                        = "${var.project_id}-p39-${var.env}-lake"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

resource "google_bigquery_dataset" "dw" {
  dataset_id                 = "p39_${var.env}_warehouse"
  location                   = "US"
  delete_contents_on_destroy = true
}

output "bucket_name" { value = google_storage_bucket.lake.name }
output "dataset_id" { value = google_bigquery_dataset.dw.dataset_id }
