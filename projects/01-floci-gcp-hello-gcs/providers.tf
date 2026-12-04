# Redirects the standard HashiCorp Google provider to local floci-gcp (:4588).
# Credentials are supplied via GOOGLE_OAUTH_ACCESS_TOKEN or var.access_token.
provider "google" {
  project               = var.project_id
  region                = var.region
  access_token          = var.access_token
  user_project_override = false

  storage_custom_endpoint = "${var.floci_endpoint}/storage/v1/"
}
