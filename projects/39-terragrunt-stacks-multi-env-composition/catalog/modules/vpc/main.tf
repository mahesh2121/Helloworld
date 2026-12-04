variable "project_id" { type = string }
variable "region" { type = string }
variable "env" { type = string }
variable "cidr" { type = string }

resource "google_compute_network" "this" {
  name                    = "p39-${var.env}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "this" {
  name          = "p39-${var.env}-subnet"
  ip_cidr_range = var.cidr
  region        = var.region
  network       = google_compute_network.this.id
}

output "vpc_name" { value = google_compute_network.this.name }
output "subnet_id" { value = google_compute_subnetwork.this.id }
