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

variable "container_image" {
  description = "Pre-pulled Docker image (`docker pull nginx:latest` for real Docker-backed Cloud Run)."
  type        = string
  default     = "nginx:latest"
}

variable "release_token" {
  description = "Increment to trigger a controlled replacement of the Cloud Run service."
  type        = string
  default     = "rev-1"
}
