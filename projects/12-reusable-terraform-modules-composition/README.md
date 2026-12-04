# Project 12 — Authoring Composable, Provider-Agnostic Terraform Modules

## Learning Objectives
- Design cohesive child modules (`modules/gcs-datalake`, `modules/pubsub-bus`) following HashiCorp's official Module Composition principles.
- Pass identity (`service_account.email`) downward via Dependency Inversion rather than embedding IAM creation inside every module.
- Understand why child modules must **never** declare `provider {}` blocks.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode
terraform output
```

## Expert Solution Points
- **No `provider` Blocks in Child Modules**: A child module with a hardcoded `provider "google" {}` cannot be used with `for_each`, `count`, or multiple provider aliases, and breaks Terragrunt's generated `provider.tf`.
- **Flat Composition Over Deep Nesting**: Prefer composing sibling modules in the root module (depth = 1) instead of nesting modules 4 levels deep.

## Cleanup
```bash
terraform destroy -auto-approve
```
