variable "project_id" { type = string }
variable "app_sa_email" { type = string }
resource "google_storage_bucket" "this" {
  name                        = "${var.project_id}-p30-dag-data"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}
resource "google_storage_bucket_iam_member" "app" {
  bucket = google_storage_bucket.this.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.app_sa_email}"
}
output "bucket_name" { value = google_storage_bucket.this.name }
