locals {
  floci_endpoint = get_env("FLOCI_GCP_ENDPOINT", "http://localhost:4588")
  project_id     = "floci-local"
  org_name       = "acme-corp"
  labels = {
    org = "acme-corp"
  }
}
