# Project 17 — Cloud Run v2 Services with GCS Volume Mounts (Real Local Containers!)

## Learning Objectives
- Deploy a `google_cloud_run_v2_service` backed by a **real local Docker container** (`nginx:latest`) on `floci-gcp` (or fast control-plane mock mode).
- Mount a Cloud Storage bucket read-only into `/usr/share/nginx/html` via Cloud Run v2 `volumes { gcs {} }`.
- Trigger deterministic redeploys using `terraform_data` + `replace_triggered_by`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh

# If using full Docker-backed mode (not mock mode), pull nginx first:
docker pull nginx:latest

terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Curl your live locally-running Cloud Run service URI!
SERVICE_URI=$(terraform output -raw service_uri)
echo "Cloud Run URI: ${SERVICE_URI}"
curl -s "${SERVICE_URI}"
```

## Expert Solution Points
- **Dedicated Runtime Service Account**: Never let Cloud Run run as the over-privileged Compute Engine default SA (`-compute@developer.gserviceaccount.com`). Always attach a dedicated least-privilege SA (`template.service_account`).
- **Pre-pull Images Locally**: In Docker-backed mode, `floci-gcp` runs your exact container image; pulling `nginx:latest` first prevents 404 image errors during `apply`.
- **`deletion_protection = false`**: Set `false` for ephemeral/lab environments and `true` for production revenue-critical Cloud Run services.

## Cleanup
```bash
terraform destroy -auto-approve
```
