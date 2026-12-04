variable "project_id" { type = string }
variable "region" { type = string }
variable "active_color" {
  type = string
  validation {
    condition     = contains(["blue", "green"], var.active_color)
    error_message = "active_color must be blue or green."
  }
}
variable "blue_release" { type = string }
variable "green_release" { type = string }

resource "google_storage_bucket" "release_router" {
  name                        = "${var.project_id}-p49-release-router"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

resource "google_cloud_run_v2_service" "blue" {
  name                = "p49-checkout-blue"
  location            = var.region
  deletion_protection = false

  labels = {
    track   = "blue"
    release = var.blue_release
    active  = var.active_color == "blue" ? "true" : "false"
  }

  template {
    containers {
      image = "nginx:latest"
      ports { container_port = 80 }
      env {
        name  = "TRACK"
        value = "blue"
      }
      env {
        name  = "RELEASE"
        value = var.blue_release
      }
    }
  }
}

resource "google_cloud_run_v2_service" "green" {
  name                = "p49-checkout-green"
  location            = var.region
  deletion_protection = false

  labels = {
    track   = "green"
    release = var.green_release
    active  = var.active_color == "green" ? "true" : "false"
  }

  template {
    containers {
      image = "nginx:latest"
      ports { container_port = 80 }
      env {
        name  = "TRACK"
        value = "green"
      }
      env {
        name  = "RELEASE"
        value = var.green_release
      }
    }
  }
}

resource "google_storage_bucket_object" "active_route" {
  bucket       = google_storage_bucket.release_router.name
  name         = "routing/active.json"
  content_type = "application/json"
  content = jsonencode({
    active_color = var.active_color
    active_uri   = var.active_color == "blue" ? google_cloud_run_v2_service.blue.uri : google_cloud_run_v2_service.green.uri
    standby_uri  = var.active_color == "blue" ? google_cloud_run_v2_service.green.uri : google_cloud_run_v2_service.blue.uri
  })
}

output "active_uri" {
  value = var.active_color == "blue" ? google_cloud_run_v2_service.blue.uri : google_cloud_run_v2_service.green.uri
}
output "blue_uri" { value = google_cloud_run_v2_service.blue.uri }
output "green_uri" { value = google_cloud_run_v2_service.green.uri }
