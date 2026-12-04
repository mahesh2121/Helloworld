# Project 36 — Secret Injection Patterns (Env Vars, `sops_decrypt_file`, & State Hygiene)

## Learning Objectives
- Inject secrets into Terragrunt without ever committing plaintext credentials into Git.
- Understand the 3 tiers of enterprise secret management in Terragrunt:
  1. **Container-only Terraform** (`manage_version_in_tf = false`) + external rotation (BEST for prod!).
  2. **`sops_decrypt_file()`** backed by Cloud KMS (great for encrypted GitOps configs).
  3. **CI OIDC + Environment Variables (`get_env`)** (great for local & ephemeral CI).

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh
cd live/dev/app-secrets

P36_APP_API_KEY="my-rotated-local-secret-99" terragrunt apply -auto-approve

# Verify secret stored in floci-gcp Secret Manager:
curl -s "http://localhost:4588/v1/projects/floci-local/secrets/p36-dev-api-key/versions/latest:access"   | jq -r '.payload.data' | base64 -d
echo ""
```

## Expert Solution Points
- **Rule of Least State Exposure**: Even if you decrypt a SOPS file in Terragrunt, passing the decrypted string into a normal Terraform resource attribute writes that plaintext into `default.tfstate`! Prefer managing **secret containers & IAM** in Terraform (`manage_version_in_tf = false`) and rotating values out-of-band or with Terraform 1.11+ write-only attributes (`secret_data_wo`).
- **Encrypt Remote State Buckets**: Always enable CMEK + strict IAM on your `*-tfstate` GCS bucket.

## Cleanup
```bash
terragrunt destroy -auto-approve
```
