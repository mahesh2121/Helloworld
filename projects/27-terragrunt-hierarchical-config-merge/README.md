# Project 27 — Hierarchical Config Inheritance (`account.hcl` → `env.hcl` → `region.hcl`)

## Learning Objectives
- Build an enterprise folder hierarchy where metadata is defined **once** at its natural scope (`account.hcl`, `env.hcl`, `region.hcl`).
- Merge hierarchical `locals` cleanly via `read_terragrunt_config(find_in_parent_folders(...))` in `root.hcl`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev/us-central1/media

terragrunt apply -auto-approve
terragrunt output labels
```

## Expert Solution Points
- **Single Source of Truth**: Adding a new region (`europe-west1`) only requires creating one `region.hcl` file — every unit underneath automatically inherits its region, GCS location, and governance labels.
- **Avoid Over-Nesting**: 3 levels (`account` → `env` → `region`) is the sweet spot. More than 4 levels makes debugging where an input originated unnecessarily hard.

## Cleanup
```bash
terragrunt destroy -auto-approve
```
