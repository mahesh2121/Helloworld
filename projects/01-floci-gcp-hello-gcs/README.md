# Project 01 — Hello World on Local Floci-GCP (Cloud Storage)

## Learning Objectives
- Connect the official `hashicorp/google` Terraform provider to local `floci-gcp` (`http://localhost:4588`) without a GCP account or billing.
- Provision your first `google_storage_bucket` and `google_storage_bucket_object`.
- Verify idempotency using the **Two-Plan Rule** (`terraform plan -detailed-exitcode`).

## File Layout
```text
01-floci-gcp-hello-gcs/
├── versions.tf     # Terraform & provider version pinning
├── providers.tf    # Google provider pointed at floci-gcp storage_custom_endpoint
├── variables.tf    # Parameterized endpoint, project, and bucket name
├── main.tf         # GCS bucket + inline text object
└── outputs.tf      # Exported bucket URL and object link
```

## Explanation
1. **`storage_custom_endpoint = "${var.floci_endpoint}/storage/v1/"`**: Notice the mandatory trailing `/`. Every GCS API call (`buckets.insert`, `objects.insert`, `buckets.get`) goes straight to `floci-gcp` on port `4588`.
2. **`access_token` + `user_project_override = false`**: Prevents the provider from searching for real Application Default Credentials (ADC) or sending quota-project headers that require real IAM lookup.
3. **`force_destroy = true`**: Allows `terraform destroy` to clean up non-empty buckets during local labs (in production, default this to `false`!).

## Commands to Run Locally
```bash
# 1. From repo root, ensure floci-gcp is running and env vars are loaded
source ../../scripts/env.sh

# 2. Initialize, validate, plan, and apply
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply -auto-approve

# 3. Verify zero drift (Two-Plan Rule — must exit 0!)
terraform plan -detailed-exitcode

# 4. Inspect directly against Floci-GCP REST API
curl -s "http://localhost:4588/storage/v1/b?project=floci-local" | jq '.items[].name'
curl -s "http://localhost:4588/storage/v1/b/floci-p01-hello-bucket/o/welcome%2Fhello.txt?alt=media"
echo ""
```

## Expert Solution Points
- **Zero Code Lock-In**: Notice `main.tf` contains **zero** Floci-specific logic. Moving to live GCP only removes `storage_custom_endpoint` and `access_token` in `providers.tf`.
- **Always Pin Provider Minor Bounds (`~> 7.36`)**: Avoid unbounded `>=` constraints that allow breaking major provider updates in CI.
- **Explicit Dependency via Reference**: `bucket = google_storage_bucket.hello.name` creates an implicit DAG edge so Terraform always creates the bucket before uploading the object and deletes the object before deleting the bucket.

## Cleanup
```bash
terraform destroy -auto-approve
```
