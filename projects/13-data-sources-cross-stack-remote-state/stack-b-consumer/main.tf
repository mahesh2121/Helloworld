# 1. Read outputs from Stack A's remote GCS state file on floci-gcp
data "terraform_remote_state" "foundation" {
  backend = "gcs"
  config = {
    bucket                  = "floci-local-tfstate"
    prefix                  = "projects/13-stack-a-foundation"
    storage_custom_endpoint = "http://localhost:4588/storage/v1/"
    access_token            = "floci-local-mock-token"
  }
}

# 2. Live API data source lookup against floci-gcp
data "google_storage_bucket" "shared" {
  name = data.terraform_remote_state.foundation.outputs.shared_bucket_name
}

# 3. Consume cross-stack outputs cleanly
resource "google_storage_bucket_object" "consumer_marker" {
  bucket       = data.google_storage_bucket.shared.name
  name         = "consumers/stack-b.json"
  content_type = "application/json"
  content = jsonencode({
    bucket_location = data.google_storage_bucket.shared.location
    reader_sa       = data.terraform_remote_state.foundation.outputs.shared_reader_email
  })
}

resource "google_storage_bucket_iam_member" "consumer_read" {
  bucket = data.google_storage_bucket.shared.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${data.terraform_remote_state.foundation.outputs.shared_reader_email}"
}

output "consumed_bucket_url" {
  value = data.google_storage_bucket.shared.url
}
