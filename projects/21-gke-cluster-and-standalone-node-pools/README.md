# Project 21 — GKE Cluster & Standalone Node Pools (Host-Mode Routing + Real k3s!)

## Learning Objectives
- Provision a production-shaped GKE cluster using the gold-standard **`remove_default_node_pool = true` + standalone `google_container_node_pool`** pattern.
- Master the `floci-gcp` **GKE host-mode endpoint requirement**: `container_custom_endpoint = "http://container.localhost:4588/"`.
- Enable Workload Identity (`${project_id}.svc.id.goog`) and dedicated node service accounts.

## Commands to Run Locally
```bash
source ../../scripts/env.sh

# Ensure container.localhost resolves to 127.0.0.1 (automatic on macOS & systemd-resolved Linux)
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Inspect cluster & standalone node pool on floci-gcp:
curl -s "http://container.localhost:4588/v1/projects/floci-local/locations/us-central1/clusters/p21-platform-gke"   | jq '{name, status, endpoint, nodePools: [.nodePools[].name]}'
```

## Expert Solution Points
- **Why `remove_default_node_pool = true`?** In GKE, changing almost any `node_config` field on an embedded default pool forces **full cluster destruction and recreation**. Managing `google_container_node_pool` independently lets you perform zero-downtime blue/green node pool upgrades!
- **Why Host-Mode Routing (`container.localhost:4588`)?** `hashicorp/google`'s `RemoveBasePathVersion` helper strips the last path segment of `container_custom_endpoint`, breaking path-prefixed endpoints. Using host-mode routing lets `floci-gcp` cleanly rewrite `/v1/...` → `/container/v1/...`.

## Cleanup
```bash
terraform destroy -auto-approve
```
