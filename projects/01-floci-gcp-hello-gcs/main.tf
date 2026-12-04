resource "google_storage_bucket" "hello" {
  name                        = var.bucket_name
  location                    = "US"
  storage_class               = "STANDARD"
  force_destroy               = true
  uniform_bucket_level_access = true

  labels = {
    project    = "p01"
    env        = "local"
    managed_by = "terraform"
  }
}

resource "google_storage_bucket_object" "welcome" {
  bucket       = google_storage_bucket.hello.name
  name         = "welcome/hello.txt"
  content      = "Hello from Terraform running locally on Floci-GCP!"
  content_type = "text/plain"
}
