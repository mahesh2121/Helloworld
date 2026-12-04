variable "tenant_project_id" { type = string }
variable "display_name" { type = string }
variable "billing_account" { type = string }
variable "enabled_apis" { type = list(string) }
variable "team_owner" { type = string }
variable "env" { type = string }

resource "google_project" "tenant" {
  project_id      = var.tenant_project_id
  name            = var.display_name
  billing_account = var.billing_account
  deletion_policy = "DELETE"

  labels = {
    env        = var.env
    owner      = var.team_owner
    managed_by = "project-factory"
  }
}

resource "google_project_service" "apis" {
  for_each = toset(var.enabled_apis)

  project            = google_project.tenant.project_id
  service            = each.key
  disable_on_destroy = true
}

resource "google_service_account" "deployer" {
  project      = google_project.tenant.project_id
  account_id   = "ci-deployer"
  display_name = "Automated CI/CD Deployer for ${var.tenant_project_id}"
  depends_on   = [google_project_service.apis]
}

resource "google_storage_bucket" "audit_archive" {
  project                     = google_project.tenant.project_id
  name                        = "${var.tenant_project_id}-audit-archive"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  depends_on                  = [google_project_service.apis]
}

output "project_id" { value = google_project.tenant.project_id }
output "project_number" { value = google_project.tenant.number }
output "deployer_sa_email" { value = google_service_account.deployer.email }
output "audit_bucket" { value = google_storage_bucket.audit_archive.name }
