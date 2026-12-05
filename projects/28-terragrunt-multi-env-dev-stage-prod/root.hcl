locals {
  floci_endpoint = get_env("FLOCI_GCP_ENDPOINT", "http://localhost:4588")
  project_id     = get_env("GOOGLE_CLOUD_PROJECT", "floci-local")
  region         = "us-central1"
  env_vars       = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env            = local.env_vars.locals.env
  state_bucket   = "${local.project_id}-tfstate"
  state_prefix   = "p28/${path_relative_to_include()}"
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

inputs = {
  project_id          = local.project_id
  env                 = local.env
  versioning_enabled  = local.env_vars.locals.versioning_enabled
  retention_days      = local.env_vars.locals.retention_days
  ack_deadline        = local.env_vars.locals.ack_deadline
  allow_force_destroy = local.env != "prod"
}
