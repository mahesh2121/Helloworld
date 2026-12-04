resource "google_storage_bucket" "this" {
  name                        = "${var.project_id}-p27-${var.env}-${var.region}-${var.component}"
  location                    = var.location
  storage_class               = var.storage_tier
  force_destroy               = true
  uniform_bucket_level_access = true
  labels                      = merge(var.common_labels, { component = var.component })
}
