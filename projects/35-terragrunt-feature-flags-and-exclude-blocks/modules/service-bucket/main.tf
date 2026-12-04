variable "project_id" { type = string }
variable "name" { type = string }
variable "versioning_enabled" { type = bool }

resource "google_storage_bucket" "this" {
  name                        = "${var.project_id}-p35-${var.name}"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true

  versioning {
    enabled = var.versioning_enabled
  }
}

output "bucket_name" { value = google_storage_bucket.this.name }
