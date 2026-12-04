resource "google_service_account" "web_sa" {
  account_id   = "p17-cloudrun-web"
  display_name = "P17 Cloud Run Web Runtime SA"
}

resource "google_storage_bucket" "static_site" {
  name                        = "${var.project_id}-p17-site-content"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}

resource "google_storage_bucket_object" "index_html" {
  bucket       = google_storage_bucket.static_site.name
  name         = "index.html"
  content_type = "text/html"
  content      = "<h1>Served from Cloud Run v2 + GCS Volume Mount on Local Floci-GCP!</h1>"
}

resource "terraform_data" "release_trigger" {
  input = var.release_token
}

resource "google_cloud_run_v2_service" "web" {
  name                = "p17-web-service"
  location            = var.region
  deletion_protection = false
  ingress             = "INGRESS_TRAFFIC_ALL"

  labels = {
    project    = "p17"
    managed_by = "terraform"
  }

  template {
    service_account                  = google_service_account.web_sa.email
    timeout                          = "30s"
    max_instance_request_concurrency = 16

    scaling {
      min_instance_count = 0
      max_instance_count = 2
    }

    volumes {
      name = "site-vol"
      gcs {
        bucket    = google_storage_bucket.static_site.name
        read_only = true
      }
    }

    containers {
      image = var.container_image

      ports {
        container_port = 80
      }

      env {
        name  = "APP_ENV"
        value = "floci-local"
      }

      volume_mounts {
        name       = "site-vol"
        mount_path = "/usr/share/nginx/html"
      }

      resources {
        limits = {
          cpu    = "1"
          memory = "256Mi"
        }
        cpu_idle          = true
        startup_cpu_boost = true
      }
    }
  }

  lifecycle {
    replace_triggered_by = [terraform_data.release_trigger]
  }

  depends_on = [google_storage_bucket_object.index_html]
}
