resource "google_storage_bucket" "app_data" {
  name                        = "${var.project_id}-p08-stateful-app"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true

  labels = {
    project = "p08"
    backend = "gcs-remote"
  }
}

resource "google_pubsub_topic" "state_demo" {
  name = "p08-remote-state-topic"
}
