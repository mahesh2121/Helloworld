variable "project_id" { type = string }
resource "google_storage_bucket" "this" {
  name                        = "${var.project_id}-p31-hooks-demo"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}
output "bucket_name" { value = google_storage_bucket.this.name }
