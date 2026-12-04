resource "google_service_account" "gke_nodes" {
  account_id   = "p21-gke-node-sa"
  display_name = "P21 GKE Least-Privilege Node SA"
}

resource "google_compute_network" "gke_vpc" {
  name                    = "p21-gke-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "gke_nodes" {
  name          = "p21-gke-nodes-subnet"
  ip_cidr_range = "10.30.0.0/20"
  region        = var.region
  network       = google_compute_network.gke_vpc.id
}

# PRODUCTION PATTERN: remove_default_node_pool = true + standalone google_container_node_pool!
resource "google_container_cluster" "primary" {
  name                     = "p21-platform-gke"
  location                 = var.region
  network                  = google_compute_network.gke_vpc.self_link
  subnetwork               = google_compute_subnetwork.gke_nodes.self_link
  remove_default_node_pool = true
  initial_node_count       = 1
  deletion_protection      = false

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  resource_labels = {
    platform   = "gke"
    managed_by = "terraform"
  }
}

resource "google_container_node_pool" "general" {
  name       = "general-pool"
  location   = var.region
  cluster    = google_container_cluster.primary.name
  node_count = 1

  autoscaling {
    min_node_count = 1
    max_node_count = 3
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type    = "e2-standard-2"
    service_account = google_service_account.gke_nodes.email
    oauth_scopes    = ["https://www.googleapis.com/auth/cloud-platform"]

    labels = {
      workload = "general"
    }
  }
}
