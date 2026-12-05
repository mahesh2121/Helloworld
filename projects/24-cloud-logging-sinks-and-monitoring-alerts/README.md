# Project 24 — Observability as Code: Cloud Logging Sinks, Metrics, Alerts & Uptime Checks

## Learning Objectives
- Export filtered ERROR logs into GCS with `google_logging_project_sink` and wire `unique_writer_identity` cleanly to bucket IAM.
- Define both **DELTA INT64** counter metrics and **DISTRIBUTION** latency histogram metrics (`google_logging_metric`).
- Manage SRE `google_monitoring_notification_channel`, `google_monitoring_alert_policy` (with embedded runbook documentation), and `google_monitoring_uptime_check_config` declaratively.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode
```

## Expert Solution Points
- **Endpoint Versions Matter**: Notice `logging_custom_endpoint = "${var.floci_endpoint}/v2/"` includes `/v2/`, whereas `monitoring_custom_endpoint = "${var.floci_endpoint}/"` is versionless (the Monitoring client appends `/v3/` itself!).
- **Always Set `unique_writer_identity = true`**: Using a sink-specific writer SA isolates audit-log export permissions per sink rather than sharing one legacy project-wide writer identity.

## Cleanup
```bash
terraform destroy -auto-approve
```
