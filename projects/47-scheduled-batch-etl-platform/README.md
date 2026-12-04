# Project 47 — Scheduled Batch ETL Platform (Scheduler → Pub/Sub → Cloud Run Jobs & Workers → BigQuery)

## Learning Objectives
- Combine Cloud Scheduler (`0 3 * * * UTC`), Pub/Sub dispatch, sharded 3-task Cloud Run v2 Jobs, a DLQ replay Worker Pool, and a BigQuery output dataset into one cohesive Terragrunt unit.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/prod/batch-etl

terragrunt apply -auto-approve
```

## Expert Solution Points
- **Sharded Idempotent Batch Jobs**: Setting `task_count = 3` gives each container its own `$CLOUD_RUN_TASK_INDEX` (`0`, `1`, `2`) to partition work cleanly without coordinating an external job scheduler.

## Cleanup
```bash
terragrunt destroy -auto-approve
```
