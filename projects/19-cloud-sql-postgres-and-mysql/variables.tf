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

variable "pg_app_password" {
  type      = string
  default   = "floci-pg-secret-2026"
  sensitive = true
}

variable "enable_mysql" {
  description = "Toggle secondary MySQL 8.4 instance."
  type        = bool
  default     = false
}
