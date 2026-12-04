# Project 34 — Strict Controls, `extra_arguments`, & Pre-Plan Policy Guardrails

## Learning Objectives
- Use Terragrunt `--strict-mode` to fail fast on deprecated flags, legacy syntax, or unpinned conventions in CI.
- Automatically layer `optional_var_files` via `extra_arguments` (`get_terraform_commands_that_need_vars()`).
- Combine Terragrunt `before_hook` policy gates with Terraform `postcondition` compliance assertions.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev/compliant

# Validate under Terragrunt strict mode:
terragrunt validate --strict-mode
terragrunt plan --strict-mode
terragrunt apply -auto-approve
```

## Expert Solution Points
- **Turn On `TG_STRICT_MODE=true` in CI**: Enabling strict mode in pull requests guarantees your organization never accumulates deprecated Terragrunt syntax (`run-all`, `skip`, root `terragrunt.hcl`) before major upgrades.
- **Layer Policy Checks**: Fast structural checks belong in `before_hook` / `terraform validate`; plan-graph policies belong in OPA/Conftest against `terragrunt show -json tfplan`.

## Cleanup
```bash
terragrunt destroy -auto-approve
```
