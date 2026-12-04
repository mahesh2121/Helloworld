# Project 38 — Modern Terragrunt 1.x Catalog & Explicit Stacks (`terragrunt.stack.hcl`)

## Learning Objectives
- Master Terragrunt 1.x's **4-Tier Architecture**: `catalog/modules/` → `catalog/units/` → `terragrunt.stack.hcl` → `live/<env>/`.
- Eliminate directory sprawl by materializing multiple units cleanly via `terragrunt stack generate` + `values.*` injection!

## Architecture
```text
38-terragrunt-catalog-and-stacks-intro/
├── catalog/
│   ├── modules/
│   │   ├── service-account/     # Pure Terraform module
│   │   └── pubsub/              # Pure Terraform module
│   └── units/
│       ├── service-account/     # Thin Terragrunt unit consuming `values.*`
│       └── pubsub/              # Thin Terragrunt unit with dependency on SA
└── live/
    ├── root.hcl
    └── dev/reporting/
        └── terragrunt.stack.hcl # Generates .terragrunt-stack/{service-account,pubsub}!
```

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev/reporting

# 1. Generate the unit directory tree inside .terragrunt-stack/
terragrunt stack generate

# 2. Plan & apply the entire stack in DAG order!
terragrunt stack run plan
terragrunt stack run apply --non-interactive

# 3. Inspect stack outputs across all generated units
terragrunt stack output
```

## Expert Solution Points
- **Why Terragrunt Stacks Are Game-Changing**: Instead of maintaining 200 copy-pasted leaf `terragrunt.hcl` folders across 10 environments, platform engineers publish versioned `catalog/units/` and teams instantiate entire multi-unit stacks with a single `terragrunt.stack.hcl`!
- **Never Commit `.terragrunt-stack/`**: Add `**/.terragrunt-stack/` to `.gitignore` — treat it like build output generated deterministically from `terragrunt.stack.hcl`.

## Cleanup
```bash
terragrunt stack run destroy --non-interactive
terragrunt stack clean
```
