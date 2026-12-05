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

variable "environment" {
  type    = string
  default = "prod"
}

variable "enable_versioning" {
  type    = bool
  default = true
}

variable "config_epoch" {
  description = "Bump this token to force controlled replacement of dependent artifacts."
  type        = string
  default     = "v1"
}
