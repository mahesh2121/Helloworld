# Project 50 — Grand Capstone: Enterprise Multi-Environment Full-Stack GCP Platform

## Overview
This capstone brings together **every single skill** from Projects 01–49 into one production-grade **Terragrunt 1.x Stacks** platform spanning **15 GCP services** across `dev`, `stage`, and `prod` — runnable 100% locally on `floci-gcp` and promotable to real Google Cloud simply by setting `FLOCI_LOCAL=false`!

## Integrated GCP Services (15 Services Across 4 Stack Units)
1. **`foundation-security`**: Service Usage APIs, IAM Service Accounts, Cloud KMS KeyRing + Rotating CMEK, Secret Manager + Scoped IAM
2. **`network-gke`**: Custom VPC, Regional Subnets, Firewall Rules, GKE Cluster (`remove_default_node_pool = true` + Workload Identity) + Standalone Node Pool
3. **`data-messaging`**: Versioned GCS Lake, Pub/Sub Topics & Subscriptions, Cloud SQL PostgreSQL 18, Partitioned/Clustered BigQuery Warehouse
4. **`serverless-obs`**: Cloud Run v2 Gateway, Eventarc Pub/Sub Trigger, Cloud Scheduler Heartbeat, Cloud Logging Metrics, Cloud Monitoring Channels & Alert Policies

## Architecture DAG
```text
foundation-security ──┬──▶ network-gke
                      └──▶ data-messaging ──▶ serverless-obs
```

## Commands to Run Locally
```bash
source ../../scripts/env.sh

# 1. Generate & deploy the full DEV enterprise platform stack!
(cd live/dev && terragrunt stack generate && terragrunt stack run plan && terragrunt stack run apply --non-interactive)

# 2. Verify zero drift across every unit in DEV!
(cd live/dev && terragrunt stack run plan -- -detailed-exitcode)

# 3. Promote to STAGE, then PROD!
(cd live/stage && terragrunt stack generate && terragrunt stack run apply --non-interactive)
(cd live/prod  && terragrunt stack generate && terragrunt stack run apply --non-interactive)
```

## Local-to-Production Promotion Blueprint
Look at `live/root.hcl`:
- **Local Development / PR CI (`FLOCI_LOCAL=true`, default)**: Generates `provider.tf` and `backend.tf` pointed at `http://localhost:4588` (`floci-gcp`) and auto-creates the local state bucket via `before_hook`.
- **Real Google Cloud (`FLOCI_LOCAL=false`)**: Generates clean production `provider "google" {}` and `backend "gcs" {}` with zero custom endpoints, authenticating via GCP Workload Identity Federation (OIDC) in GitHub Actions / Cloud Build!
- **Zero Resource HCL Changes**: Every single module in `catalog/modules/` is 100% identical between local Floci-GCP and production GCP!

## Cleanup
```bash
(cd live/dev   && terragrunt stack run destroy --non-interactive && terragrunt stack clean)
(cd live/stage && terragrunt stack run destroy --non-interactive && terragrunt stack clean)
(cd live/prod  && terragrunt stack run destroy --non-interactive && terragrunt stack clean)
```
