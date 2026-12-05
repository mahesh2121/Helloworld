variable "region" { type = string }
variable "api_sa_email" { type = string }
variable "receipts_bucket" { type = string }
variable "orders_topic_id" { type = string }
variable "db_connection_name" { type = string }

resource "google_cloud_run_v2_service" "orders_api" {
  name                = "p42-orders-api"
  location            = var.region
  deletion_protection = false

  template {
    service_account = var.api_sa_email
    containers {
      image = "nginx:latest"
      ports { container_port = 80 }
      env {
        name  = "RECEIPTS_BUCKET"
        value = var.receipts_bucket
      }
      env {
        name  = "DB_CONNECTION_NAME"
        value = var.db_connection_name
      }
    }
  }
}

resource "google_eventarc_trigger" "orders_to_api" {
  name            = "p42-orders-trigger"
  location        = var.region
  service_account = var.api_sa_email

  matching_criteria {
    attribute = "type"
    value     = "google.cloud.pubsub.topic.v1.messagePublished"
  }
  transport {
    pubsub { topic = var.orders_topic_id }
  }
  destination {
    cloud_run_service {
      service = google_cloud_run_v2_service.orders_api.name
      region  = var.region
      path    = "/"
    }
  }
}

output "service_uri" { value = google_cloud_run_v2_service.orders_api.uri }
output "trigger_id" { value = google_eventarc_trigger.orders_to_api.id }
