locals {
  floci_endpoint = get_env("FLOCI_GCP_ENDPOINT", "http://localhost:4588")
  project_id     = get_env("GOOGLE_CLOUD_PROJECT", "floci-local")
  region         = get_env("GOOGLE_REGION", "us-central1")
  # Toggle FLOCI_LOCAL=false to promote the EXACT SAME platform to real production GCP!
  is_local       = get_env("FLOCI_LOCAL", "true") == "true"
  state_bucket   = "${local.project_id}-tfstate"
  state_prefix   = "p50-capstone/${path_relative_to_include()}"
}

generate "versions" {
  path      = "versions.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<-EOF
    terraform {
      required_version = ">= 1.9.0"
      required_providers {
        google = {
          source  = "hashicorp/google"
          version = "~> 7.36"
        }
      }
    }
  EOF
}

generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = local.is_local ? <<-EOF
    provider "google" {
      project               = "${local.project_id}"
      region                = "${local.region}"
      access_token          = "floci-local-mock-token"
      user_project_override = false

      storage_custom_endpoint          = "${local.floci_endpoint}/storage/v1/"
      iam_beta_custom_endpoint         = "${local.floci_endpoint}/v1/"
      iam_credentials_custom_endpoint  = "${local.floci_endpoint}/v1/"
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
      billing_budgets_custom_endpoint  = "${local.floci_endpoint}/v1/"
    }
  EOF
  : <<-EOF
    provider "google" {
      project = "${local.project_id}"
      region  = "${local.region}"
    }
  EOF
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = local.is_local ? <<-EOF
    terraform {
      backend "gcs" {
        bucket                  = "${local.state_bucket}"
        prefix                  = "${local.state_prefix}"
        storage_custom_endpoint = "${local.floci_endpoint}/storage/v1/"
        access_token            = "floci-local-mock-token"
      }
    }
  EOF
  : <<-EOF
    terraform {
      backend "gcs" {
        bucket = "${local.state_bucket}"
        prefix = "${local.state_prefix}"
      }
    }
  EOF
}

errors {
  retry "transient_api" {
    retryable_errors   = ["(?s).*connection refused.*", "(?s).*429.*", "(?s).*503.*"]
    max_attempts       = 3
    sleep_interval_sec = 5
  }
}

terraform {
  before_hook "ensure_local_state_bucket" {
    commands = ["init"]
    execute = [
      "sh", "-c",
      <<-EOT
        if [ "${local.is_local}" = "true" ]; then
          code=$(curl -s -o /dev/null -w '%%{http_code}' -X POST \
            -H 'Content-Type: application/json' \
            -d '{"name":"${local.state_bucket}","versioning":{"enabled":true}}' \
            '${local.floci_endpoint}/storage/v1/b?project=${local.project_id}')
          case "$code" in 200|409) exit 0 ;; *) exit 1 ;; esac
        fi
      EOT
    ]
  }
}

inputs = {
  project_id = local.project_id
  region     = local.region
}
