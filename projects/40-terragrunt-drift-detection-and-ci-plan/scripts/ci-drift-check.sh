#!/usr/bin/env bash
# Enterprise CI Drift Detection & Safe Two-Phase Plan/Apply Script
# Exit codes from `plan -detailed-exitcode`:
#   0 = No drift (clean!)
#   1 = Error (syntax/API failure)
#   2 = Drift or pending changes detected!
set -euo pipefail

UNIT_DIR="${1:-live/prod/ledger}"
PLAN_FILE="ci.tfplan"

cd "${UNIT_DIR}"
echo "==> Running drift detection in ${UNIT_DIR}..."

set +e
terragrunt plan -detailed-exitcode -out="${PLAN_FILE}"
EXIT_CODE=$?
set -e

case "${EXIT_CODE}" in
  0)
    echo "[DRIFT-FREE] Zero drift detected in ${UNIT_DIR}."
    rm -f "${PLAN_FILE}"
    exit 0
    ;;
  2)
    echo "[DRIFT-DETECTED] Out-of-band drift or pending diff detected! Generating JSON summary..."
    terragrunt show -json "${PLAN_FILE}" | jq '{
      resource_changes: [.resource_changes[] | {address, actions: .change.actions}]
    }'
    # Blast-radius guardrail: refuse auto-apply if ANY resource is scheduled for delete!
    DELETES=$(terragrunt show -json "${PLAN_FILE}" | jq '[.resource_changes[] | select(.change.actions | index("delete"))] | length')
    if [ "${DELETES}" -gt 0 ]; then
      echo "[GUARDRAIL-BLOCK] ${DELETES} destructive deletion(s) detected! Manual SRE approval required." >&2
      exit 2
    fi
    exit 2
    ;;
  *)
    echo "[ERROR] Plan failed with exit code ${EXIT_CODE}." >&2
    exit "${EXIT_CODE}"
    ;;
esac
