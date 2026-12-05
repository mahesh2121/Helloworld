# Project 08 — Terraform `backend "gcs"` Pointed at Local Floci-GCP

## Learning Objectives
- Move off local `terraform.tfstate` files to a real remote **`backend "gcs"`** hosted inside local `floci-gcp`.
- Understand GCS state locking (`.tflock` object creation via conditional `ifGenerationMatch=0`), state versioning, and state inspection commands.
- See firsthand why Terraform forbids variables inside `backend {}` blocks — setting up the core problem Terragrunt solves in Phase 4!

## Commands to Run Locally
```bash
source ../../scripts/env.sh

# 1. Ensure the versioned local state bucket exists on floci-gcp
../../scripts/bootstrap-state-bucket.sh

# 2. Initialize the remote GCS backend and apply
terraform init
terraform apply -auto-approve

# 3. Verify that default.tfstate is stored inside floci-gcp GCS!
curl -s "http://localhost:4588/storage/v1/b/floci-local-tfstate/o?prefix=projects/08-remote-state" | jq '.items[].name'

# 4. Inspect state directly from the remote backend
terraform state list
terraform state pull | jq '{version, serial, resources: [.resources[].type]}'
```

## Expert Solution Points
- **Why No Variables in `backend "gcs"`?** Terraform evaluates the backend configuration *before* variable interpolation. This forces teams using plain Terraform to copy-paste `backend.tf` or pass `-backend-config` flags — which is the #1 reason teams adopt **Terragrunt** (see Project 26).
- **How GCS Locking Works**: Terraform creates a lock object `<prefix>/default.tflock` using atomic precondition `ifGenerationMatch=0`. If another engineer runs `apply` simultaneously, GCS returns HTTP `412 Precondition Failed` and blocks concurrent state corruption.
- **Always Version Your State Bucket**: Object versioning on the state bucket lets you recover from accidental `state rm` or corrupted state pushes.

## Cleanup
```bash
terraform destroy -auto-approve
```
