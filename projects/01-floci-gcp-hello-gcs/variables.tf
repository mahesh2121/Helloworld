variable "floci_endpoint" {
  description = "Base URL of the local floci-gcp emulator."
  type        = string
  default     = "http://localhost:4588"
}

variable "project_id" {
  description = "Local GCP project ID in floci-gcp."
  type        = string
  default     = "floci-local"
}

variable "region" {
  description = "Default GCP region."
  type        = string
  default     = "us-central1"
}

variable "access_token" {
  description = "Dummy OAuth token accepted by floci-gcp without real GCP credentials."
  type        = string
  default     = "floci-local-mock-token"
  sensitive   = true
}

variable "bucket_name" {
  description = "Globally unique name for the Cloud Storage bucket."
  type        = string
  default     = "floci-p01-hello-bucket"
}
