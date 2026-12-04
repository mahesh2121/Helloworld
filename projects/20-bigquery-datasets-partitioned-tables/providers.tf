provider "google" {
  project                   = var.project_id
  region                    = var.region
  access_token              = "floci-local-mock-token"
  user_project_override     = false
  big_query_custom_endpoint = "${var.floci_endpoint}/bigquery/v2/"
}
