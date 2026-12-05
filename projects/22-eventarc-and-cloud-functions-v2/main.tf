resource "google_service_account" "event_sa" {
  account_id   = "p22-eventarc-invoker"
  display_name = "P22 Eventarc & Functions SA"
}

# 1. Source Pub/Sub Topic + Source GCS Bucket
resource "google_pubsub_topic" "incoming" {
  name = "p22-incoming-events"
}

resource "google_storage_bucket" "fn_source" {
  name                        = "${var.project_id}-p22-fn-source"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

resource "google_storage_bucket_object" "fn_zip" {
  bucket       = google_storage_bucket.fn_source.name
  name         = "function-source-v1.zip"
  content      = "placeholder-source-archive-for-control-plane-emulation"
  content_type = "application/zip"
}

# 2. Target Cloud Run v2 Event Receiver
resource "google_cloud_run_v2_service" "receiver" {
  name                = "p22-event-receiver"
  location            = var.region
  deletion_protection = false

  template {
    service_account = google_service_account.event_sa.email

    containers {
      image = "nginx:latest"
      ports {
        container_port = 80
      }
    }
  }
}

# 3. Eventarc Trigger: Pub/Sub messagePublished → Cloud Run CloudEvent POST!
resource "google_eventarc_trigger" "pubsub_to_run" {
  name            = "p22-pubsub-to-cloudrun"
  location        = var.region
  service_account = google_service_account.event_sa.email

  matching_criteria {
    attribute = "type"
    value     = "google.cloud.pubsub.topic.v1.messagePublished"
  }

  transport {
    pubsub {
      topic = google_pubsub_topic.incoming.id
    }
  }

  destination {
    cloud_run_service {
      service = google_cloud_run_v2_service.receiver.name
      region  = var.region
      path    = "/"
    }
  }
}

# 4. Cloud Functions v2 Resource (control plane metadata emulation)
resource "google_cloudfunctions2_function" "processor" {
  name        = "p22-order-processor-fn"
  location    = var.region
  description = "Gen2 Cloud Function managed declaratively via Terraform."

  build_config {
    runtime     = "python312"
    entry_point = "handle_event"
    source {
      storage_source {
        bucket = google_storage_bucket.fn_source.name
        object = google_storage_bucket_object.fn_zip.name
      }
    }
  }

  service_config {
    max_instance_count    = 3
    available_memory      = "256M"
    timeout_seconds       = 60
    service_account_email = google_service_account.event_sa.email
  }
}
