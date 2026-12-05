# Project 42 — Complete Orders Event-Driven Microservices Platform

## Architecture (7 Integrated GCP Services in 4 Blast-Radius Layers)
```text
01-security (IAM + KMS + Secret Manager)
      │
      ├──▶ 02-messaging-storage (GCS Receipts + Pub/Sub) ──┐
      │                                                    ├──▶ 04-compute-events (Cloud Run v2 + Eventarc)
03-database (Cloud SQL PostgreSQL 18) ─────────────────────┘
```

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev

terragrunt run --all plan
terragrunt run --all apply --non-interactive
```

## Expert Solution Points
- **Layer Isolation**: Security (`01`) and Database (`03`) live in completely independent state files from stateless Compute (`04`), allowing rapid Cloud Run redeploys without touching Cloud SQL or KMS!
- **Mock Mode Tip**: Use `make up-mock` for <5s iteration on control plane, or `make up` to run real PostgreSQL 18 + real `nginx` Cloud Run containers locally!

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
