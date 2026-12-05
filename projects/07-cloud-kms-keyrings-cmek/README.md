# Project 07 — Cloud KMS Key Rings, CMEK Rotation & Real Local Cryptography

## Learning Objectives
- Provision a Cloud KMS Key Ring, a rotating AES-256-GCM symmetric CMEK, and an ECDSA P-256 asymmetric signing key.
- Test **real local AES-256-GCM encrypt/decrypt** against `floci-gcp` right after `terraform apply`.
- Understand immutability rules of KMS key rings, `destroy_scheduled_duration`, and asymmetric key rotation constraints.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform apply -auto-approve
terraform plan -detailed-exitcode

# Real AES-256-GCM encryption via floci-gcp KMS REST API!
PLAINTEXT_B64=$(printf "top-secret-order-payload" | base64)
CIPHERTEXT=$(curl -s -X POST   "http://localhost:4588/v1/projects/floci-local/locations/us-central1/keyRings/p07-platform-keyring/cryptoKeys/p07-data-cmek:encrypt"   -H "Content-Type: application/json"   -d "{"plaintext":"${PLAINTEXT_B64}"}" | jq -r '.ciphertext')
echo "Ciphertext: ${CIPHERTEXT}"

# Decrypt it back!
curl -s -X POST   "http://localhost:4588/v1/projects/floci-local/locations/us-central1/keyRings/p07-platform-keyring/cryptoKeys/p07-data-cmek:decrypt"   -H "Content-Type: application/json"   -d "{"ciphertext":"${CIPHERTEXT}"}" | jq -r '.plaintext' | base64 -d
echo ""
```

## Expert Solution Points
- **Production KMS Immutability**: On real GCP, KMS KeyRings and CryptoKeys **cannot be deleted** (only key versions can be scheduled for destruction). Always protect production KMS keys with `lifecycle { prevent_destroy = true }` and place them in a dedicated long-lived security state file!
- **`rotation_period` Rule**: GCP only permits `rotation_period` on `ENCRYPT_DECRYPT` symmetric keys (between 24 hours and 100 years). Setting it on `ASYMMETRIC_SIGN` fails API validation.
- **No `*_EMULATOR_HOST` for KMS**: Unlike Pub/Sub or GCS, Cloud KMS requires explicit `kms_custom_endpoint = "http://localhost:4588/v1/"`.

## Cleanup
```bash
terraform destroy -auto-approve
```
