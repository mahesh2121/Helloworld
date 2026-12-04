# Project 13 — Data Sources & Cross-Stack `terraform_remote_state`

## Learning Objectives
- Split infrastructure into independent blast-radius state files (`stack-a-foundation` and `stack-b-consumer`).
- Wire outputs across state files using `data "terraform_remote_state"` against local Floci-GCP GCS backend.
- Combine remote-state lookups with live provider `data "google_storage_bucket"` sources.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh

# 1. Apply Stack A first
(cd stack-a-foundation && terraform init && terraform apply -auto-approve)

# 2. Apply Stack B consuming Stack A's remote state
(cd stack-b-consumer && terraform init && terraform apply -auto-approve)
```

## Expert Solution Points
- **Why Experts Avoid Overusing `terraform_remote_state` at Scale**: `terraform_remote_state` grants Stack B read access to Stack A's **entire state JSON** (including any secrets in Stack A!) and couples Stack B directly to Stack A's backend path.
- **Better Alternatives**:
  1. In **Terragrunt** (Project 29), `dependency {}` blocks read outputs explicitly and support `mock_outputs` for `plan` before Stack A exists!
  2. In pure Terraform, publish non-sensitive identifiers via data sources or a config store.

## Cleanup
```bash
(cd stack-b-consumer && terraform destroy -auto-approve)
(cd stack-a-foundation && terraform destroy -auto-approve)
```
