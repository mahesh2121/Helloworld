# Project 11 — Zero-Downtime State Surgery: `moved {}`, `removed {}`, & `import {}`

## Learning Objectives
- Refactor resource names and migrate `count` → `for_each` cleanly in Git using `moved {}` blocks (never manual `terraform state mv` in production!).
- Understand declarative state detachment via `removed { lifecycle { destroy = false } }` (Terraform 1.7+).
- Practice declarative brownfield adoption via `import {}` blocks + `terraform plan -generate-config-out=generated.tf`.

## Hands-On Exercise: Try Declarative Import Locally!
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve

# 1. Create a brownfield bucket outside Terraform using curl
curl -s -X POST "http://localhost:4588/storage/v1/b?project=floci-local"   -H "Content-Type: application/json"   -d '{"name":"floci-local-p11-brownfield","location":"US"}' | jq .

# 2. Uncomment the `import {}` block in refactoring.tf and generate HCL automatically:
# terraform plan -generate-config-out=generated_import.tf
```

## Expert Solution Points
- **Why Declarative Blocks Beat CLI `state mv`/`state rm`**: CLI state commands mutate remote state out-of-band with no PR audit trail and break across multiple environments (`dev`, `stage`, `prod`). Putting `moved {}` and `removed {}` in Git lets every environment apply the exact same migration automatically!
- **When to Delete `moved {}` Blocks**: Keep them until every environment (`dev`, `stage`, `prod`) has applied at least once; then remove them in a follow-up cleanup PR.

## Cleanup
```bash
terraform destroy -auto-approve
```
