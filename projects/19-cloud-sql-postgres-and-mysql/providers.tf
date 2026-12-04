provider "google" {
  project                        = var.project_id
  region                         = var.region
  access_token                   = "floci-local-mock-token"
  user_project_override          = false
  sql_custom_endpoint            = "${var.floci_endpoint}/sql/v1beta4/"
  secret_manager_custom_endpoint = "${var.floci_endpoint}/v1/"
}
