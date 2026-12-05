# 1. Create two isolated GCP projects with billing linked in floci-gcp
resource "google_project" "tenant_a" {
  project_id      = var.tenant_a_project_id
  name            = "P15 Tenant Alpha"
  billing_account = "000000-AAAAAA-BBBBBB"
  deletion_policy = "DELETE"
  labels          = { tenant = "alpha" }
}

resource "google_project" "tenant_b" {
  project_id      = var.tenant_b_project_id
  name            = "P15 Tenant Beta"
  billing_account = "000000-AAAAAA-BBBBBB"
  deletion_policy = "DELETE"
  labels          = { tenant = "beta" }
}

# 2. Enable required GCP APIs via Service Usage in each project
resource "google_project_service" "tenant_a_apis" {
  for_each = toset(["storage.googleapis.com", "pubsub.googleapis.com"])

  project            = google_project.tenant_a.project_id
  service            = each.key
  disable_on_destroy = true
}

resource "google_project_service" "tenant_b_apis" {
  for_each = toset(["storage.googleapis.com", "pubsub.googleapis.com"])

  project            = google_project.tenant_b.project_id
  service            = each.key
  disable_on_destroy = true
}

# 3. Notice BOTH projects create a Pub/Sub topic with the EXACT SAME NAME ("events")
#    proving true multi-project isolation via provider aliases!
resource "google_pubsub_topic" "alpha_events" {
  provider   = google.tenant_a
  name       = "events"
  depends_on = [google_project_service.tenant_a_apis]
}

resource "google_pubsub_topic" "beta_events" {
  provider   = google.tenant_b
  name       = "events"
  depends_on = [google_project_service.tenant_b_apis]
}

resource "google_storage_bucket" "alpha_data" {
  provider                    = google.tenant_a
  name                        = "${var.tenant_a_project_id}-data"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  depends_on                  = [google_project_service.tenant_a_apis]
}

resource "google_storage_bucket" "beta_data" {
  provider                    = google.tenant_b
  name                        = "${var.tenant_b_project_id}-data"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  depends_on                  = [google_project_service.tenant_b_apis]
}
