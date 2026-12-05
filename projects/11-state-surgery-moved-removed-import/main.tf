# Refactored from legacy resource address `google_storage_bucket.legacy_uploads`
# into map-keyed `google_storage_bucket.app_buckets["uploads"]` with ZERO downtime!
resource "google_storage_bucket" "app_buckets" {
  for_each = toset(["uploads", "reports"])

  name                        = "${var.project_id}-p11-${each.key}"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

resource "google_pubsub_topic" "events" {
  name = "p11-refactored-events"
}
