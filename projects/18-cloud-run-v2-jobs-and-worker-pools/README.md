# Project 18 — Cloud Run v2 Batch Jobs & Non-HTTP Worker Pools

## Learning Objectives
- Provision sharded batch workloads with `google_cloud_run_v2_job` (`CLOUD_RUN_TASK_INDEX` / `CLOUD_RUN_TASK_COUNT`).
- Provision continuous background consumers using `google_cloud_run_v2_worker_pool` without exposing any HTTP ingress endpoint.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
docker pull busybox:latest   # Needed only in Docker-backed mode

terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Trigger a real Job Execution on floci-gcp!
curl -s -X POST   "http://localhost:4588/v2/projects/floci-local/locations/us-central1/jobs/p18-nightly-reconcile:run"   -H "Content-Type: application/json" -d '{}' | jq .
```

## Expert Solution Points
- **Choose the Right Cloud Run Primitive**:
  - Request/Response HTTP APIs → `google_cloud_run_v2_service`
  - Finite ETL / DB Migrations / Cron Batch → `google_cloud_run_v2_job`
  - Long-lived Kafka / Pub/Sub Pull Consumers → `google_cloud_run_v2_worker_pool`
- **Graceful SIGTERM Handling**: Always trap `TERM` in worker containers so rolling updates finish in-flight messages cleanly within the grace period.

## Cleanup
```bash
terraform destroy -auto-approve
```
