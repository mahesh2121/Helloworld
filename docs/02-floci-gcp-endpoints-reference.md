# 02 — Floci-GCP Terraform Provider & Custom Endpoints Reference

Because `floci-gcp` serves **all** emulated GCP REST and gRPC APIs on a single port (`http://localhost:4588`), every Terraform project redirects the `hashicorp/google` provider's per-service `*_custom_endpoint` attributes to `floci-gcp`.

> **Golden Rule:** Keep all Terraform resources (`google_storage_bucket`, `google_pubsub_topic`, `google_cloud_run_v2_service`, etc.) **100% identical to production GCP**. Promoting from local Floci-GCP to real Google Cloud should ONLY remove the `*_custom_endpoint` and dummy `access_token` lines from your generated `provider.tf`!

---

## 1. Master Provider Block for Floci-GCP

```hcl
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.36"
    }
  }
}

provider "google" {
  project               = var.project_id
  region                = var.region
  access_token          = var.access_token # or GOOGLE_OAUTH_ACCESS_TOKEN env var
  user_project_override = false

  # Core Storage, Messaging & Security
  storage_custom_endpoint          = "${var.floci_endpoint}/storage/v1/"
  pubsub_custom_endpoint           = "${var.floci_endpoint}/v1/"
  secret_manager_custom_endpoint   = "${var.floci_endpoint}/v1/"
  kms_custom_endpoint              = "${var.floci_endpoint}/v1/"

  # IAM (CRITICAL: use iam_beta_custom_endpoint for Service Accounts & Custom Roles!)
  iam_beta_custom_endpoint         = "${var.floci_endpoint}/v1/"
  iam_credentials_custom_endpoint  = "${var.floci_endpoint}/v1/"

  # Resource Manager, Service Usage & Cloud Billing
  resource_manager_custom_endpoint = "${var.floci_endpoint}/v1/"
  service_usage_custom_endpoint    = "${var.floci_endpoint}/v1/"
  cloud_billing_custom_endpoint    = "${var.floci_endpoint}/v1/"
  billing_budgets_custom_endpoint  = "${var.floci_endpoint}/v1/"

  # Compute Engine & GKE (CRITICAL: GKE MUST use host-mode routing!)
  compute_custom_endpoint          = "${var.floci_endpoint}/compute/v1/"
  container_custom_endpoint        = "http://container.localhost:4588/"

  # Serverless, Eventing & Scheduling
  cloud_run_custom_endpoint        = "${var.floci_endpoint}/v2/"
  cloud_run_v2_custom_endpoint     = "${var.floci_endpoint}/v2/"
  cloudfunctions2_custom_endpoint  = "${var.floci_endpoint}/v2/"
  eventarc_custom_endpoint         = "${var.floci_endpoint}/v1/"
  cloud_scheduler_custom_endpoint  = "${var.floci_endpoint}/v1/"

  # Databases & Analytics
  sql_custom_endpoint              = "${var.floci_endpoint}/sql/v1beta4/"
  big_query_custom_endpoint        = "${var.floci_endpoint}/bigquery/v2/"

  # Observability
  logging_custom_endpoint          = "${var.floci_endpoint}/v2/"
  monitoring_custom_endpoint       = "${var.floci_endpoint}/"
}
```

---

## 2. Critical Expert Gotchas (Know These Cold!)

### Gotcha 1: Trailing Slashes Are Mandatory
Every `*_custom_endpoint` in `hashicorp/google` **must** end with a trailing `/`. Omitting it causes malformed URL joins or provider validation errors.

### Gotcha 2: `iam_beta_custom_endpoint` vs Tombstoned `iam_custom_endpoint`
In `hashicorp/google` v6/v7/v8, `google_service_account` and `google_project_iam_custom_role` read **`iam_beta_custom_endpoint`** (`http://localhost:4588/v1/`). The older `iam_custom_endpoint` field is tombstoned in modern provider releases — if you only set `iam_custom_endpoint`, requests leak out to real `iam.googleapis.com`!

### Gotcha 3: GKE Requires Host-Mode Routing (`container.localhost:4588`)
The `hashicorp/google` provider's GKE client passes `container_custom_endpoint` through `RemoveBasePathVersion`, which strips the last path segment. Setting `http://localhost:4588/container/` collapses to `http://localhost:4588/` and misroutes to Managed Kafka.
**Fix:** Always use `container_custom_endpoint = "http://container.localhost:4588/"`.

### Gotcha 4: `google_project` Requires Three Endpoints Together
When managing `google_project`, Terraform refreshes billing info and project metadata on every plan/apply, so you must override all three:
- `resource_manager_custom_endpoint = "http://localhost:4588/v1/"`
- `cloud_billing_custom_endpoint    = "http://localhost:4588/v1/"`
- `service_usage_custom_endpoint    = "http://localhost:4588/v1/"`

### Gotcha 5: GCS Backend in Terragrunt (`generate "backend"` vs `remote_state`)
Terragrunt's `remote_state { backend = "gcs" }` attempts to auto-create the state bucket via the Go GCS client directly against real `storage.googleapis.com`, ignoring `storage_custom_endpoint`.
**Fix:** Use `generate "backend"` to emit `backend.tf` with `storage_custom_endpoint = "http://localhost:4588/storage/v1/"` and pair it with a `before_hook "ensure_state_bucket"` that calls `curl -X POST http://localhost:4588/storage/v1/b?project=...` before `init`!

### Gotcha 6: gRPC-Only Services (Firestore, Datastore, Cloud Tasks)
In `floci-gcp`, Firestore, Datastore, and Cloud Tasks expose gRPC (and HTTP/protobuf for Datastore) rather than the REST JSON endpoints Terraform's `google` provider requires. Interact with those via GCP SDKs (`FIRESTORE_EMULATOR_HOST=localhost:4588`) while managing all 18+ REST-supported services with Terraform & Terragrunt.

---

## 3. Quick REST Inspection Commands

| Service | Quick `curl` Verification Against Floci-GCP |
|---|---|
| GCS Buckets | `curl -s "http://localhost:4588/storage/v1/b?project=floci-local" \| jq .` |
| Pub/Sub Topics | `curl -s "http://localhost:4588/v1/projects/floci-local/topics" \| jq .` |
| Secret Manager | `curl -s "http://localhost:4588/v1/projects/floci-local/secrets" \| jq .` |
| Cloud KMS | `curl -s "http://localhost:4588/v1/projects/floci-local/locations/us-central1/keyRings" \| jq .` |
| IAM Service Accounts | `curl -s "http://localhost:4588/v1/projects/floci-local/serviceAccounts" \| jq .` |
| Cloud Run v2 Services | `curl -s "http://localhost:4588/v2/projects/floci-local/locations/us-central1/services" \| jq .` |
| Cloud SQL Instances | `curl -s "http://localhost:4588/sql/v1beta4/projects/floci-local/instances" \| jq .` |
| BigQuery Datasets | `curl -s "http://localhost:4588/bigquery/v2/projects/floci-local/datasets" \| jq .` |
| GKE Clusters | `curl -s "http://container.localhost:4588/v1/projects/floci-local/locations/us-central1/clusters" \| jq .` |
| Compute Networks | `curl -s "http://localhost:4588/compute/v1/projects/floci-local/global/networks" \| jq .` |
| Projects | `curl -s "http://localhost:4588/v1/projects" \| jq .` |
