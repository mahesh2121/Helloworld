variable "project_id" { type = string }
variable "region" { type = string }
variable "vpc_self_link" { type = string }
variable "subnet_self_link" { type = string }

resource "google_service_account" "node_sa" {
  account_id   = "p44-gke-nodes"
  display_name = "P44 GKE Node Least-Privilege SA"
}

resource "google_container_cluster" "platform" {
  name                     = "p44-enterprise-gke"
  location                 = var.region
  network                  = var.vpc_self_link
  subnetwork               = var.subnet_self_link
  remove_default_node_pool = true
  initial_node_count       = 1
  deletion_protection      = false

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
}

resource "google_container_node_pool" "system" {
  name       = "system-pool"
  location   = var.region
  cluster    = google_container_cluster.platform.name
  node_count = 1

  node_config {
    machine_type    = "e2-standard-2"
    service_account = google_service_account.node_sa.email
    labels          = { pool = "system" }
  }
}

resource "google_container_node_pool" "apps" {
  name       = "apps-pool"
  location   = var.region
  cluster    = google_container_cluster.platform.name
  node_count = 1

  autoscaling {
    min_node_count = 1
    max_node_count = 5
  }

  node_config {
    machine_type    = "e2-standard-4"
    service_account = google_service_account.node_sa.email
    labels          = { pool = "apps" }
  }
}

output "cluster_name" { value = google_container_cluster.platform.name }
output "cluster_endpoint" { value = google_container_cluster.platform.endpoint }
