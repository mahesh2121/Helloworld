# Root module composes two provider-agnostic child modules and wires their outputs!
resource "google_service_account" "pipeline" {
  account_id   = "p12-pipeline-${var.environment}"
  display_name = "P12 Composed Pipeline SA"
}

module "datalake" {
  source = "./modules/gcs-datalake"

  project_id          = var.project_id
  name_prefix         = "p12-${var.environment}"
  zones               = ["raw", "staging", "curated"]
  writer_sa_email     = google_service_account.pipeline.email
  allow_force_destroy = var.environment != "prod"
  labels              = { env = var.environment, component = "datalake" }
}

module "event_bus" {
  source = "./modules/pubsub-bus"

  topic_name          = "p12-${var.environment}-ingest-events"
  subscriptions       = ["loader", "audit"]
  publisher_sa_email  = google_service_account.pipeline.email
  subscriber_sa_email = google_service_account.pipeline.email
  labels              = { env = var.environment, component = "event-bus" }
}
