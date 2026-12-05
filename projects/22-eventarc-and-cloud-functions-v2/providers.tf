provider "google" {
  project                         = var.project_id
  region                          = var.region
  access_token                    = "floci-local-mock-token"
  user_project_override           = false
  storage_custom_endpoint         = "${var.floci_endpoint}/storage/v1/"
  pubsub_custom_endpoint          = "${var.floci_endpoint}/v1/"
  cloud_run_custom_endpoint       = "${var.floci_endpoint}/v2/"
  cloud_run_v2_custom_endpoint    = "${var.floci_endpoint}/v2/"
  eventarc_custom_endpoint        = "${var.floci_endpoint}/v1/"
  cloudfunctions2_custom_endpoint = "${var.floci_endpoint}/v2/"
  iam_beta_custom_endpoint        = "${var.floci_endpoint}/v1/"
}
