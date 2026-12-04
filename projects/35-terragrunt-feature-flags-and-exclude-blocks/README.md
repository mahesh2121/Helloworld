# Project 35 — Dynamic Feature Flags (`feature {}`) & Modern `exclude {}` Blocks

## Learning Objectives
- Control runtime behavior cleanly with Terragrunt 1.x **`feature {}`** blocks (overridable via `--feature key=value` or `TG_FEATURE`).
- Replace deprecated `skip = true` with expressive **`exclude {}`** blocks that support per-action gating (`["plan", "apply"]`, `["destroy"]`, or `["all"]`).

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev

# 1. Default run: ONLY `core` runs (`experimental-ml` is excluded cleanly!)
terragrunt run --all plan

# 2. Flip feature flags dynamically at CLI without editing HCL!
terragrunt run --all plan --feature deploy_experimental=true --feature enable_versioning=true

# 3. Apply default configuration
terragrunt run --all apply --non-interactive
```

## Expert Solution Points
- **Protect Stateful Units From `run --all destroy`**: A favorite production pattern is:
  ```hcl
  exclude {
    if      = true
    actions = ["destroy"]
  }
  ```
  on databases and KMS key rings so an accidental `run --all destroy` skips them automatically!
- **Why `exclude {}` Beats `skip = true`**: `skip` was a blunt boolean that could not distinguish between `plan`, `apply`, and `destroy` or control `exclude_dependencies`.

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
