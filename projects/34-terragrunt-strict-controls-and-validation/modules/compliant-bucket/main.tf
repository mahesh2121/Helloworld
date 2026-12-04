variable "project_id" { type = string }
variable "bucket_suffix" { type = string }
variable "default_location" { type = string }
variable "mandatory_owner" { type = string }

resource "google_storage_bucket" "this" {
  name                        = "${var.project_id}-p34-${var.bucket_suffix}"
  location                    = var.default_location
  force_destroy               = true
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  labels = {
    owner      = var.mandatory_owner
    compliance = "strict"
  }

  lifecycle {
    postcondition {
      condition     = self.public_access_prevention == "enforced"
      error_message = "Policy violation: bucket must enforce public_access_prevention!"
    }
  }
}

output "bucket_name" { value = google_storage_bucket.this.name }
