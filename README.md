# Floci-GCP + Terraform + Terragrunt: Complete 50-Project Local Mastery Tutorial

> **Zero GCP account. Zero billing. Zero cloud latency.**  
> Master production-grade **Terraform** and **modern Terragrunt 1.x** across **50 progressive, hands-on GCP projects** running 100% locally against [`floci-gcp`](https://github.com/floci-io/floci-gcp) (`http://localhost:4588`).

---

## Architecture Overview

```text
┌───────────────────────────────────────────────────────────────────────────┐
│  Your Terminal: Terraform (>= 1.9) + Terragrunt (>= 1.0) + gcloud / curl │
│  source scripts/env.sh  (GOOGLE_OAUTH_ACCESS_TOKEN + TG_PROVIDER_CACHE)  │
└───────────────────────────────────┬───────────────────────────────────────┘
                                    │ HTTP/2 REST & gRPC on :4588
                                    ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                     floci-gcp (Docker Container :4588)                    │
│  ┌──────────────────────────────┐  ┌───────────────────────────────────┐  │
│  │ In-Process GCP APIs          │  │ Docker-Backed Real Data Planes    │  │
│  │ • Cloud Storage (GCS)        │  │ • Cloud Run v2 (real containers)  │  │
│  │ • Pub/Sub · Eventarc         │  │ • Cloud SQL (Postgres 18 / MySQL) │  │
│  │ • IAM · Custom Roles · STS   │  │ • GKE (real k3s via container.*)  │  │
│  │ • Secret Manager · Cloud KMS │  │ • BigQuery (DuckDB GoogleSQL)     │  │
│  │ • Compute Engine (VPC/VM)    │  │ • Managed Kafka (Redpanda)        │  │
│  │ • Cloud Scheduler · Funcs v2 │  │   (or FLOCI_GCP_*_MOCK=true)      │  │
│  │ • Logging · Monitoring       │  └───────────────────────────────────┘  │
│  │ • Resource Mgr · Billing     │  Persistence: ./data (hybrid mode)      │
│  └──────────────────────────────┘                                         │
└───────────────────────────────────────────────────────────────────────────┘
```

---

## 5-Minute Local Quick Start

```bash
# 1. Start floci-gcp locally (full Docker-backed mode)
make up
# Or lightweight control-plane-only mock mode for low-RAM laptops / CI:
# make up-mock

# 2. Load local Floci-GCP environment variables + Terragrunt provider cache
source scripts/env.sh

# 3. Verify emulator health & bootstrap the local GCS Terraform state bucket
make health
make bootstrap

# 4. Run Project 01 (Terraform) or jump into Project 25+ (Terragrunt)!
cd projects/01-floci-gcp-hello-gcs
terraform init && terraform apply -auto-approve
```

---

## Deep-Dive Expert Reference Guides

Read these four foundational guides in [`docs/`](docs/) alongside the 50 projects:

1. **[`docs/01-local-setup.md`](docs/01-local-setup.md)** — Prerequisites, Docker Compose modes (Full vs Mock vs UI), storage durability modes (`memory`, `hybrid`, `persistent`, `wal`), and `container.localhost` setup.
2. **[`docs/02-floci-gcp-endpoints-reference.md`](docs/02-floci-gcp-endpoints-reference.md)** — Complete `hashicorp/google` custom endpoint table, GKE host-mode routing gotcha, `iam_beta_custom_endpoint` rule, and REST `curl` inspection cheat sheet.
3. **[`docs/03-terraform-expert-patterns.md`](docs/03-terraform-expert-patterns.md)** — `for_each` addressing stability, IAM additive hygiene, `precondition`/`postcondition`/`check`, zero-downtime `moved`/`removed`/`import`, and Two-Plan idempotency.
4. **[`docs/04-terragrunt-expert-patterns.md`](docs/04-terragrunt-expert-patterns.md)** — Modern Terragrunt 1.x standards (`root.hcl`, `run --all`, `exclude {}`, `errors {}`, `feature {}`, `terragrunt.stack.hcl`, `TG_PROVIDER_CACHE=1`).

---

## Complete 50-Project Curriculum (Folder-Wise)

### Phase 1 — Foundations & Core GCP Services with Terraform (Projects 01–08)
| # | Project Folder | Core Concepts & GCP Services |
|---|---|---|
| 01 | [`01-floci-gcp-hello-gcs`](projects/01-floci-gcp-hello-gcs/) | First GCS bucket & object on `floci-gcp`, `storage_custom_endpoint`, Two-Plan Rule |
| 02 | [`02-terraform-variables-validations-locals`](projects/02-terraform-variables-validations-locals/) | Typed `object()` contracts, `validation {}`, `nullable`, `sensitive`, governance `locals` |
| 03 | [`03-gcs-versioning-lifecycle-cors-iam`](projects/03-gcs-versioning-lifecycle-cors-iam/) | GCS versioning, tiered lifecycle rules, CORS, `public_access_prevention`, bucket IAM |
| 04 | [`04-iam-service-accounts-custom-roles`](projects/04-iam-service-accounts-custom-roles/) | Service accounts, `iam_beta_custom_endpoint`, custom project roles, flattened IAM matrices |
| 05 | [`05-pubsub-event-bus-dlq-filtering`](projects/05-pubsub-event-bus-dlq-filtering/) | Pub/Sub topics, DLQ routing, attribute filters, retry backoff, multi-member IAM |
| 06 | [`06-secret-manager-versioning-rotation`](projects/06-secret-manager-versioning-rotation/) | Secret Manager containers, versions, per-secret IAM, state exposure mitigation |
| 07 | [`07-cloud-kms-keyrings-cmek`](projects/07-cloud-kms-keyrings-cmek/) | Cloud KMS key rings, rotating AES-256-GCM CMEKs, EC P-256 signing keys, real local crypto |
| 08 | [`08-gcs-remote-state-backend-local`](projects/08-gcs-remote-state-backend-local/) | Terraform `backend "gcs"` pointed at local Floci-GCP, `.tflock` locking & versioning |

### Phase 2 — Expert Terraform Language, Refactoring, Modules & Testing (Projects 09–16)
| # | Project Folder | Core Concepts & GCP Services |
|---|---|---|
| 09 | [`09-meta-arguments-for-each-count-dynamic`](projects/09-meta-arguments-for-each-count-dynamic/) | Map-keyed `for_each`, binary `count`, nested `dynamic` blocks, `one()` projection |
| 10 | [`10-lifecycle-preconditions-postconditions-check`](projects/10-lifecycle-preconditions-postconditions-check/) | `precondition`, `postcondition`, `check {}`, `terraform_data`, `replace_triggered_by` |
| 11 | [`11-state-surgery-moved-removed-import`](projects/11-state-surgery-moved-removed-import/) | Zero-downtime `moved {}`, non-destructive `removed {}`, declarative `import {}` |
| 12 | [`12-reusable-terraform-modules-composition`](projects/12-reusable-terraform-modules-composition/) | Provider-agnostic child modules (`gcs-datalake`, `pubsub-bus`) & flat composition |
| 13 | [`13-data-sources-cross-stack-remote-state`](projects/13-data-sources-cross-stack-remote-state/) | Multi-stack state separation, `terraform_remote_state`, live `data` lookups |
| 14 | [`14-native-terraform-testing-tftest`](projects/14-native-terraform-testing-tftest/) | Native `terraform test` (`tests/*.tftest.hcl`), `mock_provider`, live Floci apply tests |
| 15 | [`15-multi-project-provider-aliases`](projects/15-multi-project-provider-aliases/) | `google_project`, `google_project_service`, Cloud Billing, multi-tenant `alias` providers |
| 16 | [`16-compute-vpc-subnets-firewalls-vms`](projects/16-compute-vpc-subnets-firewalls-vms/) | Custom VPC, subnets, firewalls, static IPs, VMs, disks & daily snapshot resource policies |

### Phase 3 — Serverless, Data, Containers & Observability on Floci-GCP (Projects 17–24)
| # | Project Folder | Core Concepts & GCP Services |
|---|---|---|
| 17 | [`17-cloud-run-v2-services-gcs-volumes`](projects/17-cloud-run-v2-services-gcs-volumes/) | Docker-backed Cloud Run v2 services, GCS volume mounts, controlled redeploys |
| 18 | [`18-cloud-run-v2-jobs-and-worker-pools`](projects/18-cloud-run-v2-jobs-and-worker-pools/) | Sharded Cloud Run v2 batch jobs & non-HTTP background worker pools |
| 19 | [`19-cloud-sql-postgres-and-mysql`](projects/19-cloud-sql-postgres-and-mysql/) | Cloud SQL PostgreSQL 18 & MySQL 8.4, DB/user lifecycle, Secret Manager DSN wiring |
| 20 | [`20-bigquery-datasets-partitioned-tables`](projects/20-bigquery-datasets-partitioned-tables/) | BigQuery datasets, DAY partitioning, clustering, `require_partition_filter`, JSON schemas |
| 21 | [`21-gke-cluster-and-standalone-node-pools`](projects/21-gke-cluster-and-standalone-node-pools/) | GKE host-mode routing (`container.localhost:4588`), `remove_default_node_pool`, Workload Identity |
| 22 | [`22-eventarc-and-cloud-functions-v2`](projects/22-eventarc-and-cloud-functions-v2/) | Eventarc Pub/Sub→Cloud Run CloudEvents triggers & Cloud Functions v2 control plane |
| 23 | [`23-cloud-scheduler-cron-automation`](projects/23-cloud-scheduler-cron-automation/) | Cloud Scheduler Pub/Sub & HTTP OIDC cron jobs, timezones, manual `:run` verification |
| 24 | [`24-cloud-logging-sinks-and-monitoring-alerts`](projects/24-cloud-logging-sinks-and-monitoring-alerts/) | GCS log sinks, counter & distribution log metrics, alert policies, uptime checks |

### Phase 4 — Terragrunt Core: DRY Architecture & Configuration Inheritance (Projects 25–32)
| # | Project Folder | Core Terragrunt Mastery |
|---|---|---|
| 25 | [`25-terragrunt-first-unit-and-root-hcl`](projects/25-terragrunt-first-unit-and-root-hcl/) | Modern `root.hcl`, `find_in_parent_folders("root.hcl")`, generated `provider.tf` |
| 26 | [`26-terragrunt-gcs-backend-and-before-hook`](projects/26-terragrunt-gcs-backend-and-before-hook/) | DRY generated `backend.tf`, `path_relative_to_include()`, Floci state bucket `before_hook` |
| 27 | [`27-terragrunt-hierarchical-config-merge`](projects/27-terragrunt-hierarchical-config-merge/) | 3-tier inheritance (`account.hcl` → `env.hcl` → `region.hcl`) via `read_terragrunt_config()` |
| 28 | [`28-terragrunt-multi-env-dev-stage-prod`](projects/28-terragrunt-multi-env-dev-stage-prod/) | Clean `dev` → `stage` → `prod` promotion with isolated remote state prefixes |
| 29 | [`29-terragrunt-dependencies-and-mock-outputs`](projects/29-terragrunt-dependencies-and-mock-outputs/) | Cross-unit `dependency {}`, `mock_outputs`, restricting mocks away from `apply` |
| 30 | [`30-terragrunt-run-all-dag-orchestration`](projects/30-terragrunt-run-all-dag-orchestration/) | 5-unit Diamond DAG (`iam` → `kms`/`storage`/`pubsub` → `app-config`), `terragrunt run --all` |
| 31 | [`31-terragrunt-hooks-error-handling-retry`](projects/31-terragrunt-hooks-error-handling-retry/) | `before_hook`, `after_hook`, `error_hook`, modern Terragrunt 1.x `errors { retry {} }` |
| 32 | [`32-terragrunt-exposed-includes-and-common-vars`](projects/32-terragrunt-exposed-includes-and-common-vars/) | `_envcommon/*.hcl`, multiple includes, `expose = true`, `merge_strategy = "deep"` |

### Phase 5 — Advanced Terragrunt, Security & Terragrunt 1.x Stacks (Projects 33–40)
| # | Project Folder | Core Terragrunt Mastery |
|---|---|---|
| 33 | [`33-terragrunt-provider-cache-and-performance`](projects/33-terragrunt-provider-cache-and-performance/) | Concurrency-safe `TG_PROVIDER_CACHE=1`, `--parallelism`, `-lock-timeout` tuning |
| 34 | [`34-terragrunt-strict-controls-and-validation`](projects/34-terragrunt-strict-controls-and-validation/) | `--strict-mode`, `extra_arguments` optional var files, policy guardrail hooks |
| 35 | [`35-terragrunt-feature-flags-and-exclude-blocks`](projects/35-terragrunt-feature-flags-and-exclude-blocks/) | Dynamic `feature {}` flags (`--feature k=v`) & modern `exclude {}` blocks |
| 36 | [`36-terragrunt-secret-injection-patterns`](projects/36-terragrunt-secret-injection-patterns/) | Secret injection (`get_env`, `sops_decrypt_file` pattern), container-only state hygiene |
| 37 | [`37-terragrunt-multi-region-active-active`](projects/37-terragrunt-multi-region-active-active/) | Cell-based multi-region topology (`global/` + `us-central1/` + `europe-west1/`) |
| 38 | [`38-terragrunt-catalog-and-stacks-intro`](projects/38-terragrunt-catalog-and-stacks-intro/) | Terragrunt 1.x 4-tier catalog (`modules` → `units` → `terragrunt.stack.hcl` → `live`) |
| 39 | [`39-terragrunt-stacks-multi-env-composition`](projects/39-terragrunt-stacks-multi-env-composition/) | Multi-domain stacks (`networking`, `data`, `observability`) stamped across `dev` & `prod` |
| 40 | [`40-terragrunt-drift-detection-and-ci-plan`](projects/40-terragrunt-drift-detection-and-ci-plan/) | Out-of-band ClickOps drift simulation, `-detailed-exitcode`, saved plan JSON guardrails |

### Phase 6 — Enterprise Real-World GCP Architectures (Projects 41–47)
| # | Project Folder | Production Architecture |
|---|---|---|
| 41 | [`41-landing-zone-project-factory`](projects/41-landing-zone-project-factory/) | Automated GCP Project Factory vending isolated tenant projects, APIs & audit buckets |
| 42 | [`42-orders-event-driven-microservices`](projects/42-orders-event-driven-microservices/) | 7-service Orders Platform: IAM, KMS, Secrets, GCS, Pub/Sub, Cloud SQL PG 18, Cloud Run, Eventarc |
| 43 | [`43-analytics-lakehouse-gcs-bigquery`](projects/43-analytics-lakehouse-gcs-bigquery/) | Medallion Data Lakehouse: Bronze/Silver/Gold GCS, KMS CMEK, BigQuery & Scheduler ETL |
| 44 | [`44-gke-platform-multi-tenant-foundation`](projects/44-gke-platform-multi-tenant-foundation/) | Enterprise GKE Platform: VPC, dual system/app node pools, Workload Identity & SRE alerting |
| 45 | [`45-zero-trust-security-kms-iam-secrets`](projects/45-zero-trust-security-kms-iam-secrets/) | Zero-Trust Security: custom roles, split write/read SAs, KMS hierarchy & GCS IAM enforce mode |
| 46 | [`46-observability-sre-command-center`](projects/46-observability-sre-command-center/) | Fleet-wide SRE Command Center: dynamic log metrics, SLO burn alerts & central log sink |
| 47 | [`47-scheduled-batch-etl-platform`](projects/47-scheduled-batch-etl-platform/) | Scheduled Batch ETL: Cloud Scheduler → Pub/Sub → Cloud Run Jobs & Worker Pools → BigQuery |

### Phase 7 — Expert Capstones & Production Readiness (Projects 48–50)
| # | Project Folder | Capstone Scope |
|---|---|---|
| 48 | [`48-multi-team-platform-monorepo`](projects/48-multi-team-platform-monorepo/) | Multi-team monorepo (`platform/core` shared VPC/KMS consumed by `teams/checkout` & `teams/analytics`) |
| 49 | [`49-blue-green-progressive-delivery-cloudrun`](projects/49-blue-green-progressive-delivery-cloudrun/) | Blue/Green Cloud Run v2 dual-track deployment with instant `--feature active_color` cutover/rollback |
| 50 | [`50-enterprise-capstone-full-gcp-platform`](projects/50-enterprise-capstone-full-gcp-platform/) | **Grand Capstone**: 15-service multi-env (`dev`/`stage`/`prod`) Terragrunt 1.x Stacks platform with one-flag `FLOCI_LOCAL=false` live GCP promotion |

---

## Repository Self-Verification

Verify all 50 project folders, HCL syntax balance, JSON schemas, and Floci-GCP endpoint conventions in one command:

```bash
make verify
```
