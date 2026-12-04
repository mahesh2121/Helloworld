provider "google" {
  project                          = "floci-local"
  region                           = "us-central1"
  access_token                     = "floci-local-mock-token"
  user_project_override            = false
  storage_custom_endpoint          = "http://localhost:4588/storage/v1/"
  resource_manager_custom_endpoint = "http://localhost:4588/v1/"
  cloud_billing_custom_endpoint    = "http://localhost:4588/v1/"
}
