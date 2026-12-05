provider "google" {
  project                      = var.project_id
  region                       = var.region
  access_token                 = "floci-local-mock-token"
  user_project_override        = false
  cloud_run_custom_endpoint    = "${var.floci_endpoint}/v2/"
  cloud_run_v2_custom_endpoint = "${var.floci_endpoint}/v2/"
  iam_beta_custom_endpoint     = "${var.floci_endpoint}/v1/"
}
