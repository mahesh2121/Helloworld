# Project 03 — Production GCS: Versioning, Lifecycle Rules, CORS & Granular IAM

## Learning Objectives
- Harden a Cloud Storage bucket with `uniform_bucket_level_access`, `public_access_prevention = "enforced"`, and object versioning.
- Implement tiered lifecycle rules (STANDARD → NEARLINE + archived version pruning).
- Configure browser CORS policies and least-privilege additive `google_storage_bucket_iam_member` grants.

## Explanation
- **`iam_beta_custom_endpoint`**: Required in `providers.tf` so `google_service_account` routes to `floci-gcp` (`http://localhost:4588/v1/`) instead of real GCP.
- **Separation of Duties**: `p03-media-writer` receives only `roles/storage.objectCreator` while `p03-media-reader` receives `roles/storage.objectViewer` — neither gets broad `roles/storage.admin`.
- **Archive Retention**: Enabling versioning without a `with_state = "ARCHIVED"` lifecycle rule causes unbounded storage costs over time.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Inspect bucket metadata & IAM policy on floci-gcp
curl -s "http://localhost:4588/storage/v1/b/floci-local-p03-media-archive" | jq '{name, versioning, cors, lifecycle}'
curl -s "http://localhost:4588/storage/v1/b/floci-local-p03-media-archive/iam" | jq .
```

## Expert Solution Points
- Prefer `google_storage_bucket_iam_member` over `google_storage_bucket_iam_policy` unless a single Terraform workspace owns 100% of bucket permissions.
- Always pair `uniform_bucket_level_access = true` with `public_access_prevention = "enforced"` for non-public enterprise buckets.

## Cleanup
```bash
terraform destroy -auto-approve
```
