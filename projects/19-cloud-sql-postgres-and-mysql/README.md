# Project 19 — Cloud SQL (PostgreSQL 18 & MySQL 8.4) + Secret Manager DSN Wiring

## Learning Objectives
- Provision Cloud SQL PostgreSQL 18 (`google_sql_database_instance`, `google_sql_database`, `google_sql_user`) via `sql_custom_endpoint = "http://localhost:4588/sql/v1beta4/"`.
- Publish the constructed database DSN directly into Secret Manager for downstream Cloud Run services.
- Understand Docker-backed real PostgreSQL (`postgres:18-alpine`) vs `FLOCI_GCP_SERVICES_CLOUDSQL_MOCK=true`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Inspect Cloud SQL instance via floci-gcp REST API:
curl -s "http://localhost:4588/sql/v1beta4/projects/floci-local/instances" | jq '.items[] | {name, databaseVersion, connectionName, state}'
```

## Expert Solution Points
- **Isolate Stateful Databases into Their Own State File**: Never bundle `google_sql_database_instance` inside your stateless Cloud Run Terraform state. Always separate databases into a dedicated Terragrunt unit with `deletion_protection = true` in production!
- **Real PostgreSQL vs Mock Mode**: When running `make up`, `floci-gcp` spins up a real PostgreSQL container you can connect to with `psql`. When running `make up-mock`, it completes in <1s in memory for rapid Terraform iteration.

## Cleanup
```bash
terraform destroy -auto-approve
```
