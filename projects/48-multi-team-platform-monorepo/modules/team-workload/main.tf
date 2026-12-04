variable "project_id" { type = string }
variable "region" { type = string }
variable "team_name" { type = string }
variable "subnet_cidr" { type = string }
variable "shared_vpc_id" { type = string }
variable "shared_kms_key_id" { type = string }

resource "google_compute_subnetwork" "team" {
  name          = "p48-${var.team_name}-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = var.shared_vpc_id
}

resource "google_service_account" "team" {
  account_id   = "p48-team-${var.team_name}"
  display_name = "Team ${var.team_name} Workload SA"
}

resource "google_kms_crypto_key_iam_member" "team_crypto" {
  crypto_key_id = var.shared_kms_key_id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${google_service_account.team.email}"
}

resource "google_storage_bucket" "team_data" {
  name                        = "${var.project_id}-p48-team-${var.team_name}"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
  labels                      = { team = var.team_name }
}

output "team_subnet" { value = google_compute_subnetwork.team.name }
output "team_bucket" { value = google_storage_bucket.team_data.name }
