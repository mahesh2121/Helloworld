# Project 30 — 5-Unit Diamond DAG Orchestration with `terragrunt run --all`

## Architecture (Directed Acyclic Graph)
```text
               ┌──▶ kms ───────┐
iam ───────────┼──▶ storage ───┼──▶ app-config
               └──▶ pubsub ────┘
```
Terragrunt executes `iam` first, runs `kms`, `storage`, and `pubsub` **in parallel**, and finally executes `app-config` once all three succeed! On `destroy`, it reverses the DAG automatically (`app-config` → parallel middle layer → `iam`).

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev

# Visualize the DAG in Graphviz DOT format!
terragrunt dag graph

# Plan & apply the full 5-unit DAG in dependency order
terragrunt run --all plan
terragrunt run --all apply --non-interactive

# Targeted partial execution (only storage & pubsub)
terragrunt run --all plan --queue-strict-include --queue-include-dir storage --queue-include-dir pubsub
```

## Expert Solution Points
- **Diamond DAG Concurrency**: Parallelizing independent units (`kms`, `storage`, `pubsub`) cuts multi-service apply times dramatically while preserving strict ordering where edges exist.
- **Reverse-DAG Destroy**: Destroying `app-config` before `storage` ensures the bucket object is deleted cleanly before the bucket and IAM identity are torn down.

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
