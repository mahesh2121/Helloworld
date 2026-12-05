# Project 43 — Medallion Data Lakehouse (GCS Bronze/Silver/Gold + KMS + BigQuery + Scheduler)

## Learning Objectives
- Model a Medallion Architecture (`bronze-raw`, `silver-clean`, `gold-curated`) with KMS encryption keys, FinOps-hardened BigQuery partitioned/clustered tables, and hourly Cloud Scheduler Pub/Sub ingestion triggers.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/prod

terragrunt run --all apply --non-interactive
```

## Expert Solution Points
- **Separate Warehouse Schemas From Ingestion Schedules**: Keeping BigQuery tables in `warehouse/` and cron schedules in `ingest-schedule/` lets data engineers adjust schedules without risking table schema diffs.

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
