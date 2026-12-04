# Native replacement trigger (replaces legacy null_resource!)
resource "terraform_data" "config_epoch" {
  input = var.config_epoch
}

resource "google_storage_bucket" "guarded" {
  name                        = "${var.project_id}-p10-guarded-bucket"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true

  versioning {
    enabled = var.enable_versioning
  }

  labels = {
    env        = var.environment
    managed_by = "terraform"
  }

  lifecycle {
    # Ignore out-of-band labels added by FinOps/cost-allocation bots
    ignore_changes = [labels["cost_bot_synced_at"]]

    # Cross-variable invariant checked BEFORE apply
    precondition {
      condition     = var.environment != "prod" || var.enable_versioning == true
      error_message = "Production buckets MUST have object versioning enabled."
    }

    # Guarantee verified AFTER apply against actual computed resource state
    postcondition {
      condition     = self.uniform_bucket_level_access == true
      error_message = "Bucket must enforce uniform_bucket_level_access."
    }
  }
}

resource "google_storage_bucket_object" "release_stamp" {
  bucket       = google_storage_bucket.guarded.name
  name         = "release/config.json"
  content_type = "application/json"
  content = jsonencode({
    epoch = var.config_epoch
    env   = var.environment
  })

  lifecycle {
    create_before_destroy = true
    replace_triggered_by  = [terraform_data.config_epoch]
  }
}

resource "google_pubsub_topic" "critical_events" {
  name = "p10-critical-events"

  lifecycle {
    # Change to true in real production to block accidental terraform destroy
    prevent_destroy = false
  }
}

# Continuous non-blocking compliance assertion evaluated on every plan & apply
check "bucket_compliance_check" {
  assert {
    condition     = startswith(google_storage_bucket.guarded.url, "gs://${var.project_id}-")
    error_message = "Bucket name drifted outside the project naming convention."
  }
}
