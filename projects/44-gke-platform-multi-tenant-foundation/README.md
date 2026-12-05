# Project 44 — Enterprise GKE Platform Foundation (VPC + Multi-Tier Node Pools + Monitoring)

## Learning Objectives
- Decouple `network` → `gke-cluster` → `gke-monitoring` into three Terragrunt units.
- Provision dual standalone node pools (`system-pool` for kube-system/ingress + autoscaling `apps-pool` for workloads) over host-mode `container.localhost:4588`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/prod

terragrunt run --all apply --non-interactive
curl -s "http://container.localhost:4588/v1/projects/floci-local/locations/us-central1/clusters/p44-enterprise-gke"   | jq '{name, status, nodePools: [.nodePools[].name]}'
```

## Expert Solution Points
- **Isolate System vs App Node Pools**: Keeps critical ingress controllers and CoreDNS insulated from noisy-neighbor application memory spikes.
- **Never Destroy VPC While GKE Exists**: Terragrunt's dependency graph guarantees `gke-cluster` is always torn down cleanly before `network` during `destroy`.

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
