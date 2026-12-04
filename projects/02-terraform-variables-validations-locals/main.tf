resource "google_storage_bucket" "validated" {
  name                        = local.bucket_name
  location                    = var.bucket_spec.location
  storage_class               = var.bucket_spec.storage_class
  uniform_bucket_level_access = true
  force_destroy               = local.allow_force_destroy
  labels                      = local.common_labels

  versioning {
    enabled = var.bucket_spec.versioning
  }

  lifecycle_rule {
    condition {
      age = var.bucket_spec.retention_age
    }
    action {
      type = "Delete"
    }
  }
}
