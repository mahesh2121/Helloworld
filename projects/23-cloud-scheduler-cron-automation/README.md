# Project 23 — Cloud Scheduler Cron Automation (Pub/Sub & HTTP OIDC Targets)

## Learning Objectives
- Define declarative cron automation via `google_cloud_scheduler_job` with both `pubsub_target` and `http_target` + `oidc_token`.
- Trigger an immediate manual run (`:run`) against `floci-gcp` and pull the resulting message from Pub/Sub!

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Force-run the scheduled job immediately and pull the emitted Pub/Sub message!
curl -s -X POST "http://localhost:4588/v1/projects/floci-local/locations/us-central1/jobs/p23-heartbeat-cron:run"   -H "Content-Type: application/json" -d '{}' | jq .

curl -s -X POST "http://localhost:4588/v1/projects/floci-local/subscriptions/p23-scheduled-heartbeat-sub:pull"   -H "Content-Type: application/json" -d '{"maxMessages":5}' | jq .
```

## Expert Solution Points
- **Always Specify `time_zone` Explicitly**: Never rely on default timezone assumptions — use `"UTC"` for global SRE jobs and explicit IANA zones (`"Asia/Kolkata"`, `"America/New_York"`) for business-hours jobs.
- **Idempotent Consumers**: Cloud Scheduler guarantees **at-least-once** delivery; downstream consumers must always deduplicate by job run timestamp or idempotency key.

## Cleanup
```bash
terraform destroy -auto-approve
```
