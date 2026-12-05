variable "project_id" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "zones" {
  type = list(string)
}

variable "writer_sa_email" {
  type = string
}

variable "allow_force_destroy" {
  type    = bool
  default = false
}

variable "labels" {
  type    = map(string)
  default = {}
}
