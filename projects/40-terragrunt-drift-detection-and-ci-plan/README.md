# Project 40 — Automated Drift Detection, Saved Plans & CI Blast-Radius Guardrails

## Learning Objectives
- Simulate real out-of-band cloud drift by mutating a bucket directly via `floci-gcp` REST API after `terragrunt apply`.
- Detect drift deterministically using `-detailed-exitcode` (`0 = clean`, `2 = drift`, `1 = error`).
- Parse `terragrunt show -json ci.tfplan` with `jq` to enforce automated **destructive-change blast-radius guardrails** before apply!

## Hands-On Drift Simulation Locally!
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh

# 1. Apply initial clean state
(cd live/prod/ledger && terragrunt apply -auto-approve)

# 2. Confirm zero drift (exits 0)
bash scripts/ci-drift-check.sh live/prod/ledger

# 3. Introduce out-of-band drift directly in floci-gcp (simulating console ClickOps!):
curl -s -X PATCH "http://localhost:4588/storage/v1/b/floci-local-p40-prod-ledger"   -H "Content-Type: application/json"   -d '{"labels":{"env":"prod","critical":"true","clickops":"rogue"}}' | jq '.labels'

# 4. Run drift detector again — watch it catch the rogue ClickOps change (exits 2)!
bash scripts/ci-drift-check.sh live/prod/ledger || true

# 5. Reconcile back to Git truth:
(cd live/prod/ledger && terragrunt apply -auto-approve)
```

## Expert Solution Points
- **Always Apply the Saved Plan (`-out=ci.tfplan`)**: Never run `terraform plan` in PR review and then a fresh `terraform apply -auto-approve` after merge — state or upstream data may have shifted in between!
- **Schedule Nightly Read-Only Drift Cron Jobs**: Running `ci-drift-check.sh` nightly catches manual console changes within 24 hours instead of months later during an emergency outage.

## Cleanup
```bash
(cd live/prod/ledger && terragrunt destroy -auto-approve)
```
