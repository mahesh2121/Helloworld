#!/usr/bin/env bash
# Bootstraps the local GCS bucket used for Terraform & Terragrunt remote state on floci-gcp.
set -euo pipefail

ENDPOINT="${FLOCI_GCP_ENDPOINT:-http://localhost:4588}"
PROJECT="${GOOGLE_CLOUD_PROJECT:-floci-local}"
BUCKET="${1:-${PROJECT}-tfstate}"

echo "Ensuring local Terraform state bucket '${BUCKET}' in project '${PROJECT}' at ${ENDPOINT}..."

HTTP_CODE=$(curl -s -o /tmp/floci-bucket-resp.json -w '%{http_code}' \
  -X POST \
  -H 'Content-Type: application/json' \
  -d "{\"name\":\"${BUCKET}\",\"location\":\"US\",\"versioning\":{\"enabled\":true}}" \
  "${ENDPOINT}/storage/v1/b?project=${PROJECT}")

case "${HTTP_CODE}" in
  200)
    echo "Created versioned state bucket: gs://${BUCKET}"
    ;;
  409)
    echo "State bucket already exists: gs://${BUCKET}"
    ;;
  *)
    echo "ERROR: Unexpected HTTP ${HTTP_CODE} creating bucket ${BUCKET}." >&2
    cat /tmp/floci-bucket-resp.json >&2 || true
    echo "Is floci-gcp running? Try: docker compose up -d" >&2
    exit 1
    ;;
esac
