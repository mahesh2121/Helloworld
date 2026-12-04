# Project 20 — BigQuery Datasets, Partitioned/Clustered Tables & DuckDB GoogleSQL

## Learning Objectives
- Model FinOps-optimized BigQuery tables with `time_partitioning`, `clustering`, and `require_partition_filter = true`.
- Keep schemas maintainable in dedicated JSON files (`schemas/clickstream_events.json`) loaded via `file("${path.module}/...")`.
- Stream rows and run live GoogleSQL queries locally via `floci-gcp`'s DuckDB BigQuery engine!

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Inspect dataset & table metadata on floci-gcp:
curl -s "http://localhost:4588/bigquery/v2/projects/floci-local/datasets/p20_commerce_analytics/tables/clickstream_events" | jq '{id, timePartitioning, clustering}'
```

## Expert Solution Points
- **FinOps Must-Have (`require_partition_filter = true`)**: Blocks analysts from accidentally running full-table scans over multi-terabyte event tables!
- **Schema Normalization Drift**: Always store schemas in canonical JSON (`mode` explicitly set to `REQUIRED`/`NULLABLE` and uppercase BigQuery types like `TIMESTAMP`, `STRING`, `FLOAT64`) so `terraform plan` never reports phantom diffs.

## Cleanup
```bash
terraform destroy -auto-approve
```
