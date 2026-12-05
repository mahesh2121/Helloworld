# Project 06 — Secret Manager Versioning & Scoped Least-Privilege IAM

## Learning Objectives
- Provision Secret Manager containers (`google_secret_manager_secret`) and versions (`google_secret_manager_secret_version`) on local `floci-gcp`.
- Enforce **per-secret** IAM grants rather than overly broad project-level `secretAccessor`.
- Understand Terraform state security implications when managing secret payloads.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve

# Access the latest secret version directly via floci-gcp REST API
curl -s "http://localhost:4588/v1/projects/floci-local/secrets/p06-db-password/versions/latest:access" | jq -r '.payload.data' | base64 -d
echo ""
```

## Expert Solution Points
- **Terraform State Warning**: Any `secret_data` passed to `google_secret_manager_secret_version` is persisted in Terraform state JSON (even when `sensitive = true` masks CLI output!). In production:
  1. Encrypt your remote state bucket with CMEK and restrict bucket IAM strictly.
  2. Better yet, have Terraform manage the **secret container + IAM**, and populate/rotate secret versions via CI/CD, Vault, External Secrets, or Terraform 1.11+ `secret_data_wo` (write-only attributes) so plaintext never lands in state!
- **Per-Secret Blast Radius**: Binding `roles/secretmanager.secretAccessor` on each `secret_id` ensures a compromised microservice cannot read another team's secrets in the same project.

## Cleanup
```bash
terraform destroy -auto-approve
```
