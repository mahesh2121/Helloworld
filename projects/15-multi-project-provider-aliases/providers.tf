# Default management provider (creates tenant projects & enables APIs)
provider "google" {
  project                          = "floci-local"
  region                           = var.region
  access_token                     = "floci-local-mock-token"
  user_project_override            = false
  resource_manager_custom_endpoint = "${var.floci_endpoint}/v1/"
  cloud_billing_custom_endpoint    = "${var.floci_endpoint}/v1/"
  service_usage_custom_endpoint    = "${var.floci_endpoint}/v1/"
  storage_custom_endpoint          = "${var.floci_endpoint}/storage/v1/"
}

# Tenant A provider alias
provider "google" {
  alias                            = "tenant_a"
  project                          = var.tenant_a_project_id
  region                           = var.region
  access_token                     = "floci-local-mock-token"
  user_project_override            = false
  storage_custom_endpoint          = "${var.floci_endpoint}/storage/v1/"
  pubsub_custom_endpoint           = "${var.floci_endpoint}/v1/"
  service_usage_custom_endpoint    = "${var.floci_endpoint}/v1/"
  resource_manager_custom_endpoint = "${var.floci_endpoint}/v1/"
}

# Tenant B provider alias
provider "google" {
  alias                            = "tenant_b"
  project                          = var.tenant_b_project_id
  region                           = var.region
  access_token                     = "floci-local-mock-token"
  user_project_override            = false
  storage_custom_endpoint          = "${var.floci_endpoint}/storage/v1/"
  pubsub_custom_endpoint           = "${var.floci_endpoint}/v1/"
  service_usage_custom_endpoint    = "${var.floci_endpoint}/v1/"
  resource_manager_custom_endpoint = "${var.floci_endpoint}/v1/"
}
