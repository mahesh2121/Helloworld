variable "floci_endpoint" {
  type    = string
  default = "http://localhost:4588"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "tenant_a_project_id" {
  type    = string
  default = "p15-tenant-alpha"
}

variable "tenant_b_project_id" {
  type    = string
  default = "p15-tenant-beta"
}
