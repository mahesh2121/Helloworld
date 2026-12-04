# Fast unit tests — zero cloud calls via mock_provider + command = plan!
mock_provider "google" {}

run "dev_defaults_disable_versioning_and_allow_force_destroy" {
  command = plan

  variables {
    environment  = "dev"
    service_name = "checkout"
  }

  assert {
    condition     = google_storage_bucket.service.name == "floci-local-p14-dev-checkout"
    error_message = "Bucket name did not follow naming standard."
  }

  assert {
    condition     = google_storage_bucket.service.force_destroy == true
    error_message = "Dev bucket should allow force_destroy."
  }

  assert {
    condition     = google_storage_bucket.service.versioning[0].enabled == false
    error_message = "Dev bucket should default versioning to false."
  }
}

run "prod_enforces_versioning_and_disables_force_destroy" {
  command = plan

  variables {
    environment  = "prod"
    service_name = "payments"
  }

  assert {
    condition     = google_storage_bucket.service.force_destroy == false
    error_message = "Prod bucket MUST disable force_destroy."
  }

  assert {
    condition     = google_storage_bucket.service.versioning[0].enabled == true
    error_message = "Prod bucket MUST enable versioning."
  }
}

run "invalid_environment_is_rejected" {
  command = plan

  variables {
    environment = "sandbox"
  }

  expect_failures = [
    var.environment,
  ]
}
