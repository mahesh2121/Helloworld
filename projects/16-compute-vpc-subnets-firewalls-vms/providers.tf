provider "google" {
  project                 = var.project_id
  region                  = var.region
  zone                    = var.zone
  access_token            = "floci-local-mock-token"
  user_project_override   = false
  compute_custom_endpoint = "${var.floci_endpoint}/compute/v1/"
}
