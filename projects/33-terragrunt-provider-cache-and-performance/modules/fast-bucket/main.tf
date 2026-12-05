variable "project_id" { type = string }
variable "suffix" { type = string }

resource "google_storage_bucket" "this" {
  name                        = "${var.project_id}-p33-${var.suffix}"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

output "bucket_name" { value = google_storage_bucket.this.name }
