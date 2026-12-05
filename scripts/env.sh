#!/usr/bin/env bash
# Source this file in your shell before running Terraform, Terragrunt, gcloud, or SDK scripts:
#   source scripts/env.sh

export FLOCI_GCP_ENDPOINT="${FLOCI_GCP_ENDPOINT:-http://localhost:4588}"
export GOOGLE_CLOUD_PROJECT="${GOOGLE_CLOUD_PROJECT:-floci-local}"
export GOOGLE_REGION="${GOOGLE_REGION:-us-central1}"

# Fake OAuth token — floci-gcp ignores cryptographic validation by default.
# This stops the Terraform hashicorp/google provider from searching for real ADC credentials.
export GOOGLE_OAUTH_ACCESS_TOKEN="${GOOGLE_OAUTH_ACCESS_TOKEN:-floci-local-mock-token}"

# Standard GCP SDK Emulator Environment Variables (single port 4588)
export STORAGE_EMULATOR_HOST="${FLOCI_GCP_ENDPOINT}"
export PUBSUB_EMULATOR_HOST="localhost:4588"
export FIRESTORE_EMULATOR_HOST="localhost:4588"
export DATASTORE_EMULATOR_HOST="localhost:4588"
export SECRET_MANAGER_EMULATOR_HOST="localhost:4588"
export FIREBASE_AUTH_EMULATOR_HOST="localhost:4588"

# gcloud CLI overrides for local inspection against floci-gcp
export CLOUDSDK_CORE_PROJECT="${GOOGLE_CLOUD_PROJECT}"
export CLOUDSDK_AUTH_DISABLE_CREDENTIALS="true"
export CLOUDSDK_CORE_SHOULD_PROMPT_TO_ENABLE_API="false"
export CLOUDSDK_API_ENDPOINT_OVERRIDES_STORAGE="${FLOCI_GCP_ENDPOINT}/"
export CLOUDSDK_API_ENDPOINT_OVERRIDES_PUBSUB="${FLOCI_GCP_ENDPOINT}/"
export CLOUDSDK_API_ENDPOINT_OVERRIDES_CONTAINER="${FLOCI_GCP_ENDPOINT}/container/"
export CLOUDSDK_API_ENDPOINT_OVERRIDES_SERVICEUSAGE="${FLOCI_GCP_ENDPOINT}/"

# Expert Performance Tuning: Reuse Terraform provider plugins locally across all 50 projects!
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export TF_PLUGIN_CACHE_DIR="${REPO_ROOT}/.plugin-cache"
mkdir -p "${TF_PLUGIN_CACHE_DIR}"

# Terragrunt 1.x native provider cache server (safe for parallel `terragrunt run --all`)
export TG_PROVIDER_CACHE="1"
export TG_PROVIDER_CACHE_DIR="${REPO_ROOT}/.plugin-cache"

echo "Floci-GCP local environment loaded:"
echo "  FLOCI_GCP_ENDPOINT  = ${FLOCI_GCP_ENDPOINT}"
echo "  GOOGLE_CLOUD_PROJECT= ${GOOGLE_CLOUD_PROJECT}"
echo "  TF_PLUGIN_CACHE_DIR = ${TF_PLUGIN_CACHE_DIR}"
echo "  TG_PROVIDER_CACHE   = ${TG_PROVIDER_CACHE}"
