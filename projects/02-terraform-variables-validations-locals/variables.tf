variable "floci_endpoint" {
  description = "Local floci-gcp base URL."
  type        = string
  default     = "http://localhost:4588"

  validation {
    condition     = can(regex("^https?://[^/]+$", var.floci_endpoint))
    error_message = "floci_endpoint must be an http(s) URL without a trailing slash."
  }
}

variable "project_id" {
  description = "GCP Project ID."
  type        = string
  default     = "floci-local"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be 6-30 lowercase letters, digits, or hyphens."
  }
}

variable "region" {
  description = "Allowed GCP deployment region."
  type        = string
  default     = "us-central1"

  validation {
    condition     = contains(["us-central1", "us-east1", "europe-west1", "asia-south1"], var.region)
    error_message = "region must be one of the approved enterprise regions."
  }
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be dev, stage, or prod."
  }
}

variable "access_token" {
  description = "Synthetic OAuth token for floci-gcp."
  type        = string
  default     = "floci-local-mock-token"
  sensitive   = true
}

variable "bucket_spec" {
  description = "Structured object contract for the application bucket."
  type = object({
    name_suffix   = string
    storage_class = optional(string, "STANDARD")
    location      = optional(string, "US")
    versioning    = optional(bool, true)
    retention_age = optional(number, 30)
  })
  default = {
    name_suffix   = "artifacts"
    storage_class = "STANDARD"
    location      = "US"
    versioning    = true
    retention_age = 30
  }

  validation {
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], var.bucket_spec.storage_class)
    error_message = "storage_class must be STANDARD, NEARLINE, COLDLINE, or ARCHIVE."
  }

  validation {
    condition     = var.bucket_spec.retention_age >= 1 && var.bucket_spec.retention_age <= 3650
    error_message = "retention_age must be between 1 and 3650 days."
  }
}

variable "extra_labels" {
  description = "Additional user-supplied GCP labels."
  type        = map(string)
  default = {
    cost_center = "eng-platform"
  }
}
