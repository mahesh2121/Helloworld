variable "region" { type = string }
resource "google_compute_network" "gke" {
  name                    = "p44-gke-platform-vpc"
  auto_create_subnetworks = false
}
resource "google_compute_subnetwork" "nodes" {
  name          = "p44-gke-nodes-subnet"
  ip_cidr_range = "10.44.0.0/20"
  region        = var.region
  network       = google_compute_network.gke.id
}
resource "google_compute_firewall" "internal" {
  name          = "p44-gke-allow-internal"
  network       = google_compute_network.gke.name
  source_ranges = ["10.44.0.0/16"]
  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
}
output "vpc_self_link" { value = google_compute_network.gke.self_link }
output "subnet_self_link" { value = google_compute_subnetwork.nodes.self_link }
