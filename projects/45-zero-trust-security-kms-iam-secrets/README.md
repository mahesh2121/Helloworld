# Project 45 — Zero-Trust Security Foundation (Custom Roles, KMS Hierarchy, Secrets & GCS IAM)

## Learning Objectives
- Enforce strict separation of duties: `p45-zt-ingestor` can ONLY create objects (`objectCreator`) and read its own HMAC secret, while `p45-zt-auditor` can ONLY read objects via a custom role (`p45ZeroTrustVaultReader`).
- Separate symmetric envelope encryption (`30-day rotation`) from asymmetric attestation signing (`EC_SIGN_P256_SHA256`).
- Learn how `FLOCI_GCP_SERVICES_IAM_AUTHORIZATION_MODE=enforce` tests real GCS bucket allow-policy enforcement locally!

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/prod/zero-trust

terragrunt apply -auto-approve
curl -s "http://localhost:4588/storage/v1/b/floci-local-p45-zt-vault/iam" | jq .
```

## Expert Solution Points
- **Principle of Zero Ambient Authority**: Never attach primitive roles (`roles/owner`, `roles/editor`, `roles/viewer`) to workload service accounts.
- **Test IAM Enforcement Locally**: Flip `FLOCI_GCP_SERVICES_IAM_AUTHORIZATION_MODE: enforce` in `docker-compose.yml` to verify downscoped GCS CAB tokens and bucket IAM policies before ever deploying to production GCP!

## Cleanup
```bash
terragrunt destroy -auto-approve
```
