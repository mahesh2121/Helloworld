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

variable "service_accounts" {
  description = "Map of workload service accounts and their project-level roles."
  type = map(object({
    display_name = string
    description  = string
    roles        = list(string)
  }))
  default = {
    orders-api = {
      display_name = "Orders API Runtime SA"
      description  = "Publishes order events and reads runtime secrets."
      roles        = ["roles/pubsub.publisher", "roles/secretmanager.secretAccessor"]
    }
    orders-worker = {
      display_name = "Orders Async Worker SA"
      description  = "Consumes order events and writes archive files."
      roles        = ["roles/pubsub.subscriber", "roles/storage.objectAdmin"]
    }
  }
}
