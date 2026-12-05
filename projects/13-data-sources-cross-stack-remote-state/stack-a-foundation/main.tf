resource "google_storage_bucket" "shared_assets" {
  name                        = "floci-local-p13-shared-assets"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

resource "google_service_account" "shared_reader" {
  account_id   = "p13-shared-reader"
  display_name = "P13 Shared Foundation Reader"
}

output "shared_bucket_name" {
  value = google_storage_bucket.shared_assets.name
}

output "shared_reader_email" {
  value = google_service_account.shared_reader.email
}
