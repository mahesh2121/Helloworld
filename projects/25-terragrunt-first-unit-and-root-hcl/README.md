# Project 25 — Your First Terragrunt Unit & Modern `root.hcl`

## Learning Objectives
- Eliminate copy-pasted `provider.tf` and `versions.tf` files using Terragrunt `generate` blocks in `root.hcl`.
- Adopt the **Terragrunt 1.x standard** of naming the root file `root.hcl` instead of `terragrunt.hcl`.
- Keep leaf units (`live/dev/storage/terragrunt.hcl`) tiny, declarative, and completely decoupled from Floci endpoint wiring.

## File Layout
```text
25-terragrunt-first-unit-and-root-hcl/
├── root.hcl                           # Shared provider.tf & versions.tf generation
├── modules/storage/                   # Pure, provider-agnostic Terraform module
└── live/dev/storage/terragrunt.hcl    # Thin Terragrunt unit referencing root.hcl
```

## Commands to Run Locally
```bash
source ../../scripts/env.sh
cd live/dev/storage

terragrunt init
terragrunt plan
terragrunt apply -auto-approve

# Notice the auto-generated provider.tf inside .terragrunt-cache/ — never committed to Git!
terragrunt output
```

## Expert Solution Points
- **Why `root.hcl` Instead of Root `terragrunt.hcl`?** Terragrunt 1.x deprecated calling `find_in_parent_folders()` with no argument because a root `terragrunt.hcl` looks like an executable unit to `run --all`. Naming it `root.hcl` makes the distinction unambiguous.
- **Zero Floci Coupling in Modules**: `modules/storage/` contains zero `*_custom_endpoint` references — the exact same module runs untouched in production GCP!

## Cleanup
```bash
terragrunt destroy -auto-approve
```
