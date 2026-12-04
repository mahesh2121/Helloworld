# 1. Custom-Mode VPC (NEVER use auto-mode VPCs in production!)
resource "google_compute_network" "vpc" {
  name                    = "p16-platform-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

# 2. Regional Subnets (App tier + Data tier)
resource "google_compute_subnetwork" "app" {
  name          = "p16-app-subnet"
  ip_cidr_range = "10.20.1.0/24"
  region        = var.region
  network       = google_compute_network.vpc.id
}

resource "google_compute_subnetwork" "data" {
  name          = "p16-data-subnet"
  ip_cidr_range = "10.20.2.0/24"
  region        = var.region
  network       = google_compute_network.vpc.id
}

# 3. Firewall Rules (Least-Privilege Ingress)
resource "google_compute_firewall" "allow_internal" {
  name    = "p16-allow-internal"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["0-65535"]
  }
  allow {
    protocol = "icmp"
  }

  source_ranges = ["10.20.0.0/16"]
}

resource "google_compute_firewall" "allow_http_tagged" {
  name    = "p16-allow-http-web"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["web-server"]
}

# 4. Regional Static External IP
resource "google_compute_address" "web_ip" {
  name   = "p16-web-static-ip"
  region = var.region
}

# 5. Attached Persistent Data Disk + Daily Snapshot Policy
resource "google_compute_resource_policy" "daily_snapshot" {
  name   = "p16-daily-snapshot-policy"
  region = var.region

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = "04:00"
      }
    }
    retention_policy {
      max_retention_days    = 7
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }
  }
}

resource "google_compute_disk" "app_data" {
  name = "p16-app-data-disk"
  type = "pd-standard"
  zone = var.zone
  size = 20

  labels = {
    role = "app-data"
  }
}

# 6. Compute Engine VM Instance using floci-gcp's synthetic Debian public image
resource "google_compute_instance" "web" {
  name         = "p16-web-vm-01"
  machine_type = "e2-medium"
  zone         = var.zone
  tags         = ["web-server"]

  boot_disk {
    auto_delete = true
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 15
    }
  }

  attached_disk {
    source      = google_compute_disk.app_data.id
    device_name = "app-data"
  }

  network_interface {
    subnetwork = google_compute_subnetwork.app.id

    access_config {
      nat_ip = google_compute_address.web_ip.address
    }
  }

  metadata = {
    enable-oslogin = "TRUE"
  }

  labels = {
    env        = "local"
    managed_by = "terraform"
  }
}
