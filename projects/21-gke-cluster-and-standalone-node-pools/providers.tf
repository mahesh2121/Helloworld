# CRITICAL EXPERT GOTCHA:
# GKE MUST use host-mode routing (`http://container.localhost:4588/`), NOT path mode!
# The hashicorp/google provider strips the last path segment via RemoveBasePathVersion,
# so `http://localhost:4588/container/` collapses to `http://localhost:4588/` and misroutes.
provider "google" {
  project                   = var.project_id
  region                    = var.region
  access_token              = "floci-local-mock-token"
  user_project_override     = false
  container_custom_endpoint = "http://container.localhost:4588/"
  compute_custom_endpoint   = "${var.floci_endpoint}/compute/v1/"
  iam_beta_custom_endpoint  = "${var.floci_endpoint}/v1/"
}
