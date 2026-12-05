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

variable "task_count" {
  type    = number
  default = 2
}

variable "worker_instances" {
  type    = number
  default = 1
}
