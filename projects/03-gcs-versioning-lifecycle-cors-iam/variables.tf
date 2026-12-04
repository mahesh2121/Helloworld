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

variable "allowed_origins" {
  description = "CORS origins allowed to upload/fetch browser assets."
  type        = list(string)
  default     = ["http://localhost:3000", "https://app.example.local"]
}
