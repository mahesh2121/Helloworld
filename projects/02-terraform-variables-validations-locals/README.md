# Project 02 — Expert Variables, Custom Validations, `nullable`, & `locals`

## Learning Objectives
- Design strongly typed Terraform contracts using `object({...})` with `optional(type, default)`.
- Fail fast at plan time using multi-rule `validation {}` blocks and regex/whitelist checks.
- Build deterministic resource naming and governance labeling pipelines in `locals.tf`.

## Explanation
- **Input Validation Gates**: Bad inputs (invalid GCP storage class, typo in region name, invalid project ID format) fail in milliseconds before Terraform ever makes an HTTP request.
- **Label Merge Order**: Putting mandatory governance labels (`managed_by`, `env`) as the **second** argument to `merge(var.extra_labels, {...})` prevents callers from accidentally overwriting compliance tags.
- **Environment-Derived Safety**: `allow_force_destroy = var.environment != "prod"` embeds operational safety directly into HCL logic.

## Commands to Run Locally
```bash
source ../../scripts/env.sh
terraform init
terraform plan
terraform apply -auto-approve

# Test custom tfvars override:
terraform plan -var-file=example.tfvars

# Test validation failure (must reject invalid storage class immediately!):
terraform plan -var='bucket_spec={name_suffix="bad",storage_class="GLACIER"}'
```

## Expert Solution Points
- Always set `nullable = false` on variables used in `locals` expressions (`contains`, `regex`, `lower`) so passing `null` cannot trigger cryptic runtime errors.
- Avoid `type = any` in production modules — typed `object()` schemas catch misspelled keys at `terraform validate` time.
- Keep `locals.tf` separate from `main.tf` so naming standards and computed tags are immediately discoverable.

## Cleanup
```bash
terraform destroy -auto-approve
```
