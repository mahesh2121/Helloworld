resource "google_storage_bucket" "this" {
  name                        = var.bucket_name
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  labels                      = merge(var.labels, { managed_by = "terragrunt" })
}
