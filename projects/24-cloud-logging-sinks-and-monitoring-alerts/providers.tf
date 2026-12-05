provider "google" {
  project                    = var.project_id
  region                     = var.region
  access_token               = "floci-local-mock-token"
  user_project_override      = false
  storage_custom_endpoint    = "${var.floci_endpoint}/storage/v1/"
  logging_custom_endpoint    = "${var.floci_endpoint}/v2/"
  monitoring_custom_endpoint = "${var.floci_endpoint}/"
}
