provider "google" {
  project                  = "floci-local"
  region                   = "us-central1"
  access_token             = "floci-local-mock-token"
  user_project_override    = false
  storage_custom_endpoint  = "http://localhost:4588/storage/v1/"
  iam_beta_custom_endpoint = "http://localhost:4588/v1/"
}
