# Project 46 — SRE Observability Command Center (Dynamic Multi-Service Metrics & SLO Alerts)

## Learning Objectives
- Generate standardized log-based error metrics and SLO burn-rate alert policies across a fleet of microservices (`checkout`, `payments`, `inventory`) using `for_each`.
- Route all ERROR logs to a central immutable GCS archive sink automatically.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/prod/sre

terragrunt apply -auto-approve
terragrunt output alert_policies
```

## Expert Solution Points
- **Monitoring-as-Code Scales Effortlessly**: Onboarding a new microservice (`shipping`) only requires adding one string to `inputs.services` — its log metric, alert policy, runbook link, and pager routing are provisioned identically in seconds!

## Cleanup
```bash
terragrunt destroy -auto-approve
```
