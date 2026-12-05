# Project 49 — Blue/Green Progressive Delivery on Cloud Run v2

## Learning Objectives
- Maintain live `blue` (`v1-4-0`) and `green` (`v1-5-0-rc1`) Cloud Run v2 tracks side-by-side.
- Execute instant zero-downtime cutover and instant rollback using Terragrunt's `--feature active_color=green` flag!

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/prod/checkout-bg

# 1. Deploy both tracks with blue active
terragrunt apply -auto-approve
terragrunt output

# 2. Smoke-test green URI, then cut over traffic to green instantaneously:
terragrunt apply -auto-approve --feature active_color=green

# 3. Instant rollback to blue if metrics regress:
terragrunt apply -auto-approve --feature active_color=blue
```

## Expert Solution Points
- **Warm Standby Eliminates Rollback Latency**: Because both `blue` and `green` remain deployed during the soak window, rolling back is a sub-second routing flip rather than waiting minutes for an image rebuild + redeploy!

## Cleanup
```bash
terragrunt destroy -auto-approve
```
