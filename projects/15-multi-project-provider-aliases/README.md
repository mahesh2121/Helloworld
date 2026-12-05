# Project 15 — Multi-Project Isolation, `google_project`, Service Usage & Provider `alias`

## Learning Objectives
- Provision real multi-tenant GCP projects (`google_project`) with billing account linkage and Service Usage API enablement (`google_project_service`) in `floci-gcp`.
- Route resources cleanly across multiple projects using `provider "google" { alias = ... }`.
- Understand why `google_project` requires overriding Resource Manager, Cloud Billing, and Service Usage endpoints together.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Verify both projects exist and isolate identically-named "events" topics!
curl -s "http://localhost:4588/v1/projects" | jq '.projects[].projectId'
curl -s "http://localhost:4588/v1/projects/p15-tenant-alpha/topics" | jq '.topics[].name'
curl -s "http://localhost:4588/v1/projects/p15-tenant-beta/topics" | jq '.topics[].name'
```

## Expert Solution Points
- **Three-Endpoint Rule for `google_project`**: Terraform reads billing info on every refresh of `google_project`. Always configure `resource_manager_custom_endpoint`, `cloud_billing_custom_endpoint`, and `service_usage_custom_endpoint` together.
- **Always `depends_on = [google_project_service.*]`**: On real GCP, provisioning a Pub/Sub topic or Cloud Run service before its API finishes enabling causes race-condition `403 API not enabled` errors.

## Cleanup
```bash
terraform destroy -auto-approve
```
