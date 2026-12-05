variable "project_id" { type = string }
variable "region" { type = string }
variable "env" { type = string }
variable "cidr" { type = string }
variable "app_sa_email" { type = string }

resource "google_compute_network" "vpc" {
  name                    = "p50-${var.env}-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "primary" {
  name          = "p50-${var.env}-subnet"
  ip_cidr_range = var.cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_firewall" "internal" {
  name          = "p50-${var.env}-allow-internal"
  network       = google_compute_network.vpc.name
  source_ranges = [var.cidr]
  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
}

resource "google_container_cluster" "gke" {
  name                     = "p50-${var.env}-gke"
  location                 = var.region
  network                  = google_compute_network.vpc.self_link
  subnetwork               = google_compute_subnetwork.primary.self_link
  remove_default_node_pool = true
  initial_node_count       = 1
  deletion_protection      = false

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
}

resource "google_container_node_pool" "primary" {
  name       = "primary-pool"
  location   = var.region
  cluster    = google_container_cluster.gke.name
  node_count = 1
  node_config {
    machine_type    = "e2-standard-2"
    service_account = var.app_sa_email
  }
}

output "vpc_name" { value = google_compute_network.vpc.name }
output "gke_cluster_name" { value = google_container_cluster.gke.name }
