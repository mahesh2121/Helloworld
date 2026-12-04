# Project 26 — DRY GCS Remote State (`path_relative_to_include()`) & Auto-Bootstrap Hook

## Learning Objectives
- Automatically compute isolated remote state prefixes (`p26/live/dev/orders-topic`, `p26/live/dev/payments-topic`) from the folder hierarchy using `path_relative_to_include()`.
- Solve the #1 Floci-GCP + Terragrunt gotcha: why `generate "backend"` + `before_hook "ensure_floci_state_bucket"` beats `remote_state` for local emulators.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
cd live/dev

# Apply both units; each automatically bootstraps the bucket & writes its own state path!
terragrunt run --all apply --non-interactive

# Verify BOTH isolated state objects exist inside local floci-gcp GCS!
curl -s "http://localhost:4588/storage/v1/b/floci-local-tfstate/o?prefix=p26/" | jq '.items[].name'
```

## Expert Solution Points
- **Why `generate "backend"` Over `remote_state` on Floci-GCP**: Terragrunt's `remote_state` block invokes an internal Go GCS client to auto-create missing buckets, bypassing `storage_custom_endpoint` and hitting real `storage.googleapis.com`. Generating `backend.tf` + running an idempotent `curl` `before_hook` (`200|409`) works 100% locally!
- **Zero State Path Collisions**: Because `prefix` is derived from `path_relative_to_include()`, copying a unit directory to a new environment automatically isolates its state file.

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
