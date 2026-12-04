# Project 28 — Multi-Environment Promotion (`dev` → `stage` → `prod`)

## Learning Objectives
- Deploy one immutable Terraform module (`modules/orders-core`) across `dev`, `stage`, and `prod` with zero code duplication.
- Enforce environment-appropriate durability and retention policies purely via `env.hcl`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh

# Promote environment-by-environment (production best practice!)
(cd live/dev   && terragrunt run --all apply --non-interactive)
(cd live/stage && terragrunt run --all apply --non-interactive)
(cd live/prod  && terragrunt run --all apply --non-interactive)

# Compare state prefixes in floci-gcp GCS:
curl -s "http://localhost:4588/storage/v1/b/floci-local-tfstate/o?prefix=p28/" | jq '.items[].name'
```

## Expert Solution Points
- **Directory Isolation Beats Terraform Workspaces**: Separate environment folders (`live/dev`, `live/stage`, `live/prod`) allow different module versions per environment (e.g. `v1.3.0` in `dev`, `v1.2.0` in `prod`) and eliminate accidental cross-environment applies from forgetting `terraform workspace select`.
- **Promote Safely**: Always apply `dev` → validate → `stage` → soak → `prod`, never `run --all` across all three environments simultaneously in production!

## Cleanup
```bash
cd live && terragrunt run --all destroy --non-interactive
```
