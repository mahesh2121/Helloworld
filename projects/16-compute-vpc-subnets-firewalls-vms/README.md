# Project 16 — Compute Engine: Custom VPC, Subnets, Firewalls, VMs, Disks & Snapshot Policies

## Learning Objectives
- Build a real Custom-Mode GCP VPC network topology (`google_compute_network`, `google_compute_subnetwork`, `google_compute_firewall`, `google_compute_address`) on local `floci-gcp`.
- Provision a Compute Engine VM (`e2-medium` with `debian-cloud/debian-12`), attach an independent persistent disk, and define a daily `google_compute_resource_policy` snapshot schedule.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Inspect VPCs, subnets, and VM instances via floci-gcp Compute REST API
curl -s "http://localhost:4588/compute/v1/projects/floci-local/global/networks" | jq '.items[].name'
curl -s "http://localhost:4588/compute/v1/projects/floci-local/zones/us-central1-a/instances" | jq '.items[] | {name, machineType, status}'
```

## Expert Solution Points
- **Always Set `auto_create_subnetworks = false`**: Auto-mode VPCs allocate overlapping `10.128.0.0/9` CIDRs in every region, blocking VPC Peering, VPNs, and Shared VPC architectures.
- **Tag-Scoped Firewalls**: Targeting `["web-server"]` rather than opening ports VPC-wide limits lateral exposure.
- **Snapshot `start_time` Validation**: Both GCP and `floci-gcp` enforce UTC-aligned 4-hour boundaries (`00:00`, `04:00`, `08:00`, `12:00`, `16:00`, `20:00`) for daily snapshot schedules.

## Cleanup
```bash
terraform destroy -auto-approve
```
