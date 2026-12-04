variable "project_id" { type = string }
variable "region" { type = string }

resource "google_compute_network" "shared_vpc" {
  name                    = "p48-shared-platform-vpc"
  auto_create_subnetworks = false
}
resource "google_kms_key_ring" "shared" {
  name     = "p48-shared-platform-kr"
  location = var.region
  project  = var.project_id
}
resource "google_kms_crypto_key" "shared" {
  name     = "p48-shared-platform-key"
  key_ring = google_kms_key_ring.shared.id
  purpose  = "ENCRYPT_DECRYPT"
}

output "vpc_id" { value = google_compute_network.shared_vpc.id }
output "kms_key_id" { value = google_kms_crypto_key.shared.id }
