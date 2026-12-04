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

variable "db_password" {
  description = "Application database password (inject via TF_VAR_db_password in CI)."
  type        = string
  default     = "local-dev-super-secret-change-me"
  sensitive   = true
}

variable "api_signing_key" {
  description = "Webhook HMAC signing key."
  type        = string
  default     = "hmac-local-key-2026"
  sensitive   = true
}
