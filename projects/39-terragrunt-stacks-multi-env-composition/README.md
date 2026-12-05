# Project 39 — Multi-Environment Stack Composition (`networking` + `data` + `observability`)

## Learning Objectives
- Stamp out identical multi-domain environments (`dev` and `prod`) with non-overlapping VPC CIDRs, BigQuery datasets, GCS lakes, and Monitoring channels using two tiny `terragrunt.stack.hcl` files.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh

# Generate and apply dev stack:
(cd live/dev && terragrunt stack generate && terragrunt stack run apply --non-interactive)

# Generate and apply prod stack:
(cd live/prod && terragrunt stack generate && terragrunt stack run apply --non-interactive)
```

## Expert Solution Points
- **Consistent Environment Parity**: Because `dev` and `prod` instantiate the exact same catalog units, staging bugs caused by "missing monitoring" or "different VPC topology" vanish.
- **Version Pinning in Production Catalogs**: In real multi-repo setups, point `source = "git::https://github.com/org/infra-catalog.git//units/vpc?ref=v1.4.0"` so `dev` can test `v1.5.0` before promoting `prod`.

## Cleanup
```bash
(cd live/dev  && terragrunt stack run destroy --non-interactive && terragrunt stack clean)
(cd live/prod && terragrunt stack run destroy --non-interactive && terragrunt stack clean)
```
