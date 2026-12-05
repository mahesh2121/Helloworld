locals {
  floci_endpoint = get_env("FLOCI_GCP_ENDPOINT", "http://localhost:4588")
  project_id     = get_env("GOOGLE_CLOUD_PROJECT", "floci-local")
  region         = "us-central1"
  state_bucket   = "${local.project_id}-tfstate"
  state_prefix   = "p31/${path_relative_to_include()}"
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

# Modern Terragrunt 1.x `errors {}` block (replaces legacy retryable_errors!)
errors {
  retry "transient_floci_or_gcp_api" {
    retryable_errors = [
      "(?s).*connection refused.*",
      "(?s).*503 Service Unavailable.*",
      "(?s).*429 Too Many Requests.*",
      "(?s).*timeout while waiting for state.*",
    ]
    max_attempts       = 3
    sleep_interval_sec = 5
  }
}

terraform {
  before_hook "check_floci_reachable" {
    commands = ["plan", "apply", "destroy"]
    execute = [
      "sh", "-c",
      "curl -fsS '${local.floci_endpoint}/storage/v1/b?project=${local.project_id}' >/dev/null || (echo 'ERROR: floci-gcp unreachable at ${local.floci_endpoint}' >&2; exit 1)"
    ]
  }

  before_hook "fmt_guard" {
    commands = ["validate", "plan"]
    execute  = ["sh", "-c", "echo '[before_hook] Validating unit ${path_relative_to_include()}'"]
  }

  after_hook "post_apply_audit_log" {
    commands     = ["apply"]
    execute      = ["sh", "-c", "echo '[after_hook] Successfully applied unit: ${path_relative_to_include()} at '$(date -u +%Y-%m-%dT%H:%M:%SZ)"]
    run_on_error = false
  }

  error_hook "notify_on_failure" {
    commands  = ["apply", "plan"]
    execute   = ["sh", "-c", "echo '[error_hook] Failure detected in unit ${path_relative_to_include()} — inspect logs above!' >&2"]
    on_errors = [".*"]
  }
}
