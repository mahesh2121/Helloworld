# Project 10 — `lifecycle`, `precondition`, `postcondition`, `check`, & `terraform_data`

## Learning Objectives
- Enforce cross-variable compliance rules with `precondition` and verify real API outcomes with `postcondition`.
- Use Terraform's built-in `terraform_data` + `replace_triggered_by` (replacing the legacy `hashicorp/null` provider!).
- Author continuous non-blocking `check {}` assertions and selective `ignore_changes` rules.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve

# 1. Watch precondition block an insecure prod bucket immediately:
terraform plan -var="environment=prod" -var="enable_versioning=false"

# 2. Force controlled replacement via terraform_data:
terraform plan -var="config_epoch=v2"
```

## Expert Solution Points
- **Prefer `terraform_data` Over `null_resource`**: Built right into Terraform 1.4+ with zero extra provider downloads.
- **Avoid `ignore_changes = all`**: Masking every attribute turns Terraform into a write-once script and hides security drift. Ignore only specific map keys like `labels["cost_bot_synced_at"]`.
- **When to Use `check` vs `precondition`**: `precondition`/`postcondition` hard-fail an apply; `check` surfaces warnings continuously without blocking emergency hotfixes.

## Cleanup
```bash
terraform destroy -auto-approve
```
