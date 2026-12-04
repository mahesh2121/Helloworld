provider "google" {
  project                          = var.project_id
  region                           = var.region
  access_token                     = "floci-local-mock-token"
  user_project_override            = false
  iam_beta_custom_endpoint         = "${var.floci_endpoint}/v1/"
  resource_manager_custom_endpoint = "${var.floci_endpoint}/v1/"
}
