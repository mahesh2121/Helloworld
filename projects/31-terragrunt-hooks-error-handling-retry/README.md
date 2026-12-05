# Project 31 — Lifecycle Hooks (`before`, `after`, `error`) & Modern `errors {{}}` Retry Blocks

## Learning Objectives
- Guard every `plan`/`apply` with pre-flight health checks via `before_hook`.
- Record post-apply audit trails via `after_hook` (`run_on_error = false`) and alert on failures via `error_hook`.
- Configure resilient transient-error retries using the **modern Terragrunt 1.x `errors { retry "..." {} }`** block.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev/demo

terragrunt apply -auto-approve
```

## Expert Solution Points
- **Keep Hooks Fast & Idempotent**: Never put destructive mutations inside `before_hook` — hooks run even during `plan` if misconfigured! Always scope `commands = [...]` tightly.
- **Modern `errors {{}}` Block**: Unlike legacy global `retryable_errors`, named `retry` blocks let you define separate backoff policies for rate limits (429) vs transient network blips (`connection refused`).

## Cleanup
```bash
terragrunt destroy -auto-approve
```
