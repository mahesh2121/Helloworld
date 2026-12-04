# Project 29 — Cross-Unit `dependency` Blocks & Safe `mock_outputs`

## Learning Objectives
- Pass outputs cleanly from `live/dev/iam` into `live/dev/storage` using Terragrunt `dependency {}` without `terraform_remote_state` coupling.
- Configure `mock_outputs` + `mock_outputs_allowed_terraform_commands` so `terragrunt run --all plan` succeeds on greenfield environments before `iam` has ever been applied!

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev

# 1. Run `plan` BEFORE anything exists — mock_outputs makes greenfield planning succeed!
terragrunt run --all plan

# 2. Apply in automatic DAG order (iam first, then storage with REAL SA email!)
terragrunt run --all apply --non-interactive
```

## Expert Solution Points
- **NEVER Allow `apply` in `mock_outputs_allowed_terraform_commands`**: If `apply` is included, Terragrunt could silently inject fake `"mock-sa@..."` emails into real cloud IAM policies if an upstream output is missing!
- **Shallow Merge Strategy**: `mock_outputs_merge_strategy_with_state = "shallow"` lets newly added outputs in an upstream unit be mocked during `plan` while existing outputs still come from real state!

## Cleanup
```bash
terragrunt run --all destroy --non-interactive
```
