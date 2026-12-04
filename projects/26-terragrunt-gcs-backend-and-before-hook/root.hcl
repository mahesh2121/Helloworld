locals {
  floci_endpoint = get_env("FLOCI_GCP_ENDPOINT", "http://localhost:4588")
  project_id     = get_env("GOOGLE_CLOUD_PROJECT", "floci-local")
  region         = get_env("GOOGLE_REGION", "us-central1")
  state_bucket   = "${local.project_id}-tfstate"
  state_prefix   = "p26/${path_relative_to_include()}"
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
provider "google" {
  project               = "${local.project_id}"
  region                = "${local.region}"
  access_token          = "floci-local-mock-token"
  user_project_override = false

  storage_custom_endpoint          = "${local.floci_endpoint}/storage/v1/"
  iam_beta_custom_endpoint         = "${local.floci_endpoint}/v1/"
  secret_manager_custom_endpoint   = "${local.floci_endpoint}/v1/"
  kms_custom_endpoint              = "${local.floci_endpoint}/v1/"
  pubsub_custom_endpoint           = "${local.floci_endpoint}/v1/"
  big_query_custom_endpoint        = "${local.floci_endpoint}/bigquery/v2/"
  cloud_run_custom_endpoint        = "${local.floci_endpoint}/v2/"
  cloud_run_v2_custom_endpoint     = "${local.floci_endpoint}/v2/"
  sql_custom_endpoint              = "${local.floci_endpoint}/sql/v1beta4/"
  compute_custom_endpoint          = "${local.floci_endpoint}/compute/v1/"
  container_custom_endpoint        = "http://container.localhost:4588/"
  eventarc_custom_endpoint         = "${local.floci_endpoint}/v1/"
  cloudfunctions2_custom_endpoint  = "${local.floci_endpoint}/v2/"
  cloud_scheduler_custom_endpoint  = "${local.floci_endpoint}/v1/"
  logging_custom_endpoint          = "${local.floci_endpoint}/v2/"
  monitoring_custom_endpoint       = "${local.floci_endpoint}/"
  service_usage_custom_endpoint    = "${local.floci_endpoint}/v1/"
  resource_manager_custom_endpoint = "${local.floci_endpoint}/v1/"
  cloud_billing_custom_endpoint    = "${local.floci_endpoint}/v1/"
}
  EOF
}

# EXPERT FLOCI-GCP PATTERN:
# Use generate "backend" (NOT remote_state) because Terragrunt's built-in GCS
# auto-bucket creator ignores storage_custom_endpoint and calls real storage.googleapis.com!
generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    terraform {
      backend "gcs" {
        bucket                  = "${local.state_bucket}"
        prefix                  = "${local.state_prefix}"
        storage_custom_endpoint = "${local.floci_endpoint}/storage/v1/"
        access_token            = "floci-local-mock-token"
      }
    }
  EOF
}

terraform {
  # Automatically ensures the local Floci-GCP state bucket exists before every `init`!
  before_hook "ensure_floci_state_bucket" {
    commands = ["init"]
    execute = [
      "sh", "-c",
      <<-EOT
        code=$(curl -s -o /dev/null -w '%%{http_code}' -X POST \
          -H 'Content-Type: application/json' \
          -d '{"name":"${local.state_bucket}","versioning":{"enabled":true}}' \
          '${local.floci_endpoint}/storage/v1/b?project=${local.project_id}')
        case "$code" in
          200|409) exit 0 ;;
          *) echo "Failed to ensure state bucket ${local.state_bucket} (HTTP $code). Is floci-gcp running?" >&2; exit 1 ;;
        esac
      EOT
    ]
  }
}
