resource "google_storage_bucket" "service" {
  name                        = "${var.project_id}-p14-${var.environment}-${var.service_name}"
  location                    = "US"
  force_destroy               = var.environment != "prod"
  uniform_bucket_level_access = true

  versioning {
    enabled = var.environment == "prod"
  }

  labels = {
    env     = var.environment
    service = var.service_name
  }
}

resource "google_pubsub_topic" "service_events" {
  name = "p14-${var.environment}-${var.service_name}-events"

  labels = {
    env     = var.environment
    service = var.service_name
  }
}
