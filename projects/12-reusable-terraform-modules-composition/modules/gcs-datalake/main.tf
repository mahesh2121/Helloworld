resource "google_storage_bucket" "zone" {
  for_each = toset(var.zones)

  name                        = "${var.project_id}-${var.name_prefix}-${each.key}"
  location                    = "US"
  force_destroy               = var.allow_force_destroy
  uniform_bucket_level_access = true
  labels                      = merge(var.labels, { zone = each.key, managed_by = "terraform" })

  versioning {
    enabled = true
  }
}

resource "google_storage_bucket_iam_member" "writer" {
  for_each = google_storage_bucket.zone

  bucket = each.value.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${var.writer_sa_email}"
}
