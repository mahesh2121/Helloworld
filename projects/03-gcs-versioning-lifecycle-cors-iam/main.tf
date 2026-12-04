resource "google_service_account" "media_writer" {
  account_id   = "p03-media-writer"
  display_name = "Project 03 Media Bucket Writer"
}

resource "google_service_account" "media_reader" {
  account_id   = "p03-media-reader"
  display_name = "Project 03 Media Bucket Reader"
}

resource "google_storage_bucket" "media_archive" {
  name                        = "${var.project_id}-p03-media-archive"
  location                    = "US"
  storage_class               = "STANDARD"
  force_destroy               = true
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  # Transition objects to cheaper storage after 30 days
  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type          = "SetStorageClass"
      storage_class = "NEARLINE"
    }
  }

  # Expire noncurrent versions keeping only the 3 newest historical revisions
  lifecycle_rule {
    condition {
      num_newer_versions = 3
      with_state         = "ARCHIVED"
    }
    action {
      type = "Delete"
    }
  }

  cors {
    origin          = var.allowed_origins
    method          = ["GET", "HEAD", "PUT", "POST"]
    response_header = ["Content-Type", "ETag", "x-goog-meta-*"]
    max_age_seconds = 3600
  }

  labels = {
    project    = "p03"
    tier       = "media"
    managed_by = "terraform"
  }
}

# Granular, additive IAM members (never clobbers other bindings)
resource "google_storage_bucket_iam_member" "writer" {
  bucket = google_storage_bucket.media_archive.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_service_account.media_writer.email}"
}

resource "google_storage_bucket_iam_member" "reader" {
  bucket = google_storage_bucket.media_archive.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.media_reader.email}"
}

resource "google_storage_bucket_object" "manifest" {
  bucket       = google_storage_bucket.media_archive.name
  name         = "config/manifest.json"
  content_type = "application/json"
  content = jsonencode({
    service = "media-archive"
    version = "1.0.0"
    cors    = var.allowed_origins
  })
}
