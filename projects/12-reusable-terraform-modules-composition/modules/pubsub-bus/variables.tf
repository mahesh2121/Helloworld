variable "topic_name" {
  type = string
}

variable "subscriptions" {
  type = list(string)
}

variable "publisher_sa_email" {
  type = string
}

variable "subscriber_sa_email" {
  type = string
}

variable "labels" {
  type    = map(string)
  default = {}
}
