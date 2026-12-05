# Project 33 — Terragrunt Provider Cache Server (`TG_PROVIDER_CACHE`) & Performance Tuning

## Learning Objectives
- Eliminate redundant 150 MB `hashicorp/google` downloads across parallel units using Terragrunt's built-in concurrency-safe **Provider Cache Server** (`TG_PROVIDER_CACHE=1`).
- Tune `terragrunt run --all --parallelism` alongside Terraform `-parallelism` and `-lock-timeout`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev

# Notice TG_PROVIDER_CACHE=1 is already exported by scripts/env.sh!
# Time applying 4 independent units concurrently with a single cached provider binary:
time terragrunt run --all apply --parallelism 4 --non-interactive
```

## Expert Solution Points
- **Why `TG_PROVIDER_CACHE=1` Beats Raw `TF_PLUGIN_CACHE_DIR`**: Native `TF_PLUGIN_CACHE_DIR` is NOT concurrency-safe — running `terragrunt run --all` across 10 units simultaneously can corrupt `.terraform` downloads with `text file busy` or partial zip writes! Terragrunt's `TG_PROVIDER_CACHE=1` spins up a local localhost caching proxy that serializes provider downloads safely.
- **Avoid Over-Parallelizing Against Real GCP**: On real GCP APIs, set `--parallelism 4` to `8` so you don't trip project-wide IAM or Service Usage API rate quotas (HTTP 429).

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
