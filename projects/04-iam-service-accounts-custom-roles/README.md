# Project 04 — IAM Service Accounts, Custom Roles & Flattened Role Matrices

## Learning Objectives
- Create multiple workload service accounts dynamically with `for_each`.
- Flatten nested `map(object({ roles = list(string) }))` structures into stable, collision-free `for_each` keys.
- Author least-privilege `google_project_iam_custom_role` definitions and attach them cleanly.

## Explanation
1. **Why Flatten in `locals.tf`?** Terraform's `for_each` requires a 1-dimensional map or set of strings. Using `merge([for sa_key, sa in ... : { for role in sa.roles : "${sa_key}|${role}" => ... }]...)` gives every single IAM grant a readable, deterministic address (`google_project_iam_member.workload_roles["orders-api|roles/pubsub.publisher"]`).
2. **Authoritative vs Additive IAM**:
   - `google_project_iam_policy`: Replaces **all** IAM on the project (dangerous!).
   - `google_project_iam_binding`: Replaces **all** members for one role (breaks when two modules grant the same role!).
   - `google_project_iam_member`: Safely adds/removes one member+role tuple (used here!).

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Inspect service accounts and custom roles on floci-gcp
curl -s "http://localhost:4588/v1/projects/floci-local/serviceAccounts" | jq '.accounts[].email'
curl -s "http://localhost:4588/v1/projects/floci-local/roles" | jq '.roles[].name'
```

## Expert Solution Points
- **`iam_beta_custom_endpoint` Gotcha**: In `hashicorp/google` v7+, `google_service_account` and `google_project_iam_custom_role` call `iam_beta_custom_endpoint` (`http://localhost:4588/v1/`). Never rely on tombstoned `iam_custom_endpoint`.
- Never embed static JSON service account keys (`google_service_account_key`) unless strictly required for legacy workloads — prefer Workload Identity Federation or short-lived impersonation tokens.

## Cleanup
```bash
terraform destroy -auto-approve
```
