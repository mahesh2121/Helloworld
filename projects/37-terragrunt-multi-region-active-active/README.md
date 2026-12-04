# Project 37 — Multi-Region Active-Active Cells (`global/` + `us-central1/` + `europe-west1/`)

## Architecture
```text
live/prod/
├── global/core/          # Global Service Account + Global Pub/Sub Bus
├── us-central1/cell/     # US GCS Bucket + Regional KMS Key + US Consumer Sub
└── europe-west1/cell/    # EU GCS Bucket + Regional KMS Key + EU Consumer Sub
```

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/prod

# Applies global/core first, then provisions US and EU cells concurrently!
terragrunt run --all apply --non-interactive
```

## Expert Solution Points
- **Cell-Based Blast-Radius Isolation**: Regional cells (`us-central1`, `europe-west1`) own independent state files and independent regional KMS key rings — rolling out a change to EU can never touch US infrastructure.
- **Global vs Regional Ownership**: Never duplicate global GCP resources (Service Accounts, VPC networks, global Pub/Sub topics) inside regional modules — always place them in `global/`.

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
