variable "project_id" { type = string }
variable "env" { type = string }

resource "google_storage_bucket" "critical" {
  name                        = "${var.project_id}-p40-${var.env}-ledger"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true

  labels = {
    env      = var.env
    critical = "true"
  }
}

output "bucket_name" { value = google_storage_bucket.critical.name }
