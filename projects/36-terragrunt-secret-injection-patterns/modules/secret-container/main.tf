variable "project_id" { type = string }
variable "secret_id" { type = string }
variable "seed_value" {
  type      = string
  sensitive = true
}
variable "manage_version_in_tf" {
  description = "Set false in production so Terraform owns only the secret container + IAM, keeping plaintext OUT of state!"
  type        = bool
  default     = true
}

resource "google_secret_manager_secret" "this" {
  project   = var.project_id
  secret_id = var.secret_id

  replication {
    auto {}
  }

  labels = {
    managed_by = "terragrunt"
    security   = "high"
  }
}

resource "google_secret_manager_secret_version" "seed" {
  count = var.manage_version_in_tf ? 1 : 0

  secret      = google_secret_manager_secret.this.id
  secret_data = var.seed_value
}

output "secret_name" { value = google_secret_manager_secret.this.name }
