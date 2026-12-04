#!/usr/bin/env bash
# Checks floci-gcp availability and displays emulated service status.
set -euo pipefail

ENDPOINT="${FLOCI_GCP_ENDPOINT:-http://localhost:4588}"
PROJECT="${GOOGLE_CLOUD_PROJECT:-floci-local}"

echo "==> Checking floci-gcp health at ${ENDPOINT}..."
if curl -fsS "${ENDPOINT}/_floci-gcp/health" 2>/dev/null; then
  echo ""
elif curl -fsS "${ENDPOINT}/_floci/health" 2>/dev/null; then
  echo ""
else
  echo "(Health route returned non-200; checking GCS REST API directly...)"
fi

echo "==> Probing Cloud Storage API (${ENDPOINT}/storage/v1/b?project=${PROJECT})..."
curl -fsS "${ENDPOINT}/storage/v1/b?project=${PROJECT}"
echo ""

echo "==> Probing GKE Host-Mode Routing (http://container.localhost:4588)..."
if curl -fsS -H "Authorization: Bearer floci-local-mock-token" \
  "http://container.localhost:4588/v1/projects/${PROJECT}/locations/us-central1/clusters" >/dev/null 2>&1; then
  echo "OK: container.localhost:4588 resolves and responds!"
else
  echo "WARN: container.localhost:4588 did not resolve. Add '127.0.0.1 container.localhost' to /etc/hosts for GKE projects."
fi

echo "==> Checking local CLI prerequisites..."
for cmd in docker terraform terragrunt curl jq; do
  if command -v "${cmd}" >/dev/null 2>&1; then
    printf "  [OK]      %-12s %s\n" "${cmd}" "$(command -v "${cmd}")"
  else
    printf "  [MISSING] %-12s (install before running labs)\n" "${cmd}"
  fi
done
