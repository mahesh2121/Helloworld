# Project 14 — Native Terraform Testing (`terraform test` + `mock_provider` + Floci-GCP)

## Learning Objectives
- Write fast, zero-dependency unit tests in `tests/unit_plan.tftest.hcl` using `mock_provider "google" {}` and `expect_failures`.
- Write real end-to-end integration tests in `tests/integration_floci.tftest.hcl` (`command = apply`) that provision real resources in local `floci-gcp` and automatically tear them down!

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init

# Run unit tests only (works even offline without floci-gcp!):
terraform test -filter=tests/unit_plan.tftest.hcl

# Run full unit + live floci-gcp integration test suite:
terraform test -verbose
```

## Expert Solution Points
- **Testing Pyramid for IaC**: Put 80% of naming/validation/compliance checks in `command = plan` + `mock_provider` tests (run in <1s on every commit), and 20% in `command = apply` integration tests against `floci-gcp` in PR CI!
- **`expect_failures`**: Explicitly prove that your `validation {}` and `precondition {}` guardrails actually fail when given invalid inputs.
- **Auto-Cleanup**: `terraform test` automatically destroys every resource created by `command = apply` runs even if an assertion fails.
