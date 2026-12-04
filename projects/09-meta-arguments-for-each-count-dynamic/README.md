# Project 09 — Mastering `for_each`, `count`, `dynamic` Blocks & `one()`

## Learning Objectives
- Replace brittle index-based `count` collections with stable map-keyed `for_each`.
- Generate conditional and repeating nested blocks cleanly via `dynamic` with custom `iterator` names.
- Safely project optional `count` resources in outputs using `one(resource[*].attr)`.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve

# Confirm clean addresses in state:
terraform state list

# Toggle audit bucket off without affecting any tiered bucket:
terraform plan -var="enable_audit_bucket=false"
```

## Expert Solution Points
- **Why `count` Breaks Collections**: With `count = length(var.names)`, deleting index `0` shifts index `1 -> 0` and `2 -> 1`, causing Terraform to destroy and recreate every remaining bucket! Map-keyed `for_each` completely eliminates index-shift cascades.
- **Readable `dynamic` Blocks**: Always set `iterator = rule` on nested `dynamic` blocks so `rule.value` is readable instead of verbose `lifecycle_rule.value`.
- **Avoid Overusing `dynamic`**: Use `dynamic` only when the block count genuinely varies per caller. Static blocks are easier to read and diff.

## Cleanup
```bash
terraform destroy -auto-approve
```
