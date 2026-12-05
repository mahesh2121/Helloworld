variable "floci_endpoint" {
  type    = string
  default = "http://localhost:4588"
}

variable "project_id" {
  type    = string
  default = "floci-local"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "enable_audit_bucket" {
  description = "Binary toggle demonstrating the ONLY safe use case for count."
  type        = bool
  default     = true
}

variable "buckets" {
  description = "Map of GCS buckets with dynamic lifecycle rules and CORS policies."
  type = map(object({
    storage_class = optional(string, "STANDARD")
    versioning    = optional(bool, true)
    lifecycle_rules = optional(list(object({
      action_type   = string
      storage_class = optional(string)
      age_days      = number
    })), [])
    cors_origins = optional(list(string), [])
  }))
  default = {
    raw = {
      storage_class = "STANDARD"
      versioning    = true
      lifecycle_rules = [
        { action_type = "SetStorageClass", storage_class = "NEARLINE", age_days = 30 },
        { action_type = "Delete", age_days = 365 }
      ]
    }
    curated = {
      storage_class = "STANDARD"
      versioning    = true
      lifecycle_rules = [
        { action_type = "SetStorageClass", storage_class = "COLDLINE", age_days = 90 }
      ]
      cors_origins = ["http://localhost:3000"]
    }
    exports = {
      storage_class = "NEARLINE"
      versioning    = false
      lifecycle_rules = [
        { action_type = "Delete", age_days = 14 }
      ]
    }
  }
}
