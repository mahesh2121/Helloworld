# 03 — Terraform Expert Patterns & Architectural Principles

Becoming a Terraform expert is less about memorizing resource arguments and more about mastering **state mechanics, graph determinism, blast-radius control, contract design, and zero-downtime refactoring**.

---

## 1. Addressing Stability: `for_each` Over `count`
- **Rule:** Never use `count` for collections where items can be inserted or removed in the middle (buckets, service accounts, subnets, IAM roles). Removing index `0` shifts every subsequent index and triggers catastrophic destroy/recreate cascades.
- **Expert Pattern:** Key resources by a stable, human-meaningful map key (`for_each = var.buckets`) and reserve `count` exclusively for binary feature toggles (`count = var.enable_audit_sink ? 1 : 0`).

## 2. IAM Authoritative vs Additive Hygiene
In GCP Terraform, choosing the wrong IAM resource causes silent privilege revocations in production:
- `*_iam_policy` — **Authoritative for the entire resource.** Replaces ALL bindings. Use only when one state owns 100% of a resource's IAM.
- `*_iam_binding` — **Authoritative per role.** Replaces all members for that specific role. Never split the same role across two `*_iam_binding` resources.
- `*_iam_member` — **Additive (safest default).** Adds/removes one `(role, member)` tuple without clobbering other teams or Google-managed service agents.

## 3. Defensive Contracts: `validation`, `precondition`, `postcondition`, `check`
- **`variable { validation {} }`** — Fail fast during input parsing before touching any API.
- **`lifecycle { precondition {} }`** — Enforce cross-variable or data-source invariants before creating/updating a resource.
- **`lifecycle { postcondition {} }`** — Verify guarantees on computed attributes after apply (e.g., ensuring CMEK or uniform bucket-level access is active).
- **`check {}` blocks** — Continuous non-blocking infrastructure assertions evaluated on every plan/apply (ideal for compliance and uptime checks).

## 4. Zero-Downtime State Refactoring
- **`moved {}`** — Rename resources, migrate `count` → `for_each`, or extract resources into child modules **without destroying live infrastructure**.
- **`removed { lifecycle { destroy = false } }`** — Cleanly detach a resource from Terraform state declaratively via PR review instead of ad-hoc `terraform state rm` CLI commands.
- **`import {}`** — Declaratively bring brownfield resources into state during `plan`/`apply`.

## 5. Idempotency & Zero-Drift Convergence
An expert always validates a module with the **Two-Plan Rule**:
```bash
terraform apply -auto-approve
terraform plan -detailed-exitcode   # MUST exit 0 (No changes)!
```
Exit code `2` right after an apply signals perpetual drift (e.g., unnormalized labels, default field mismatch, or conflicting IAM bindings).

## 6. Module Design Checklist
1. **No `provider` blocks inside reusable child modules** (declare `required_providers` only; accept providers from the root module).
2. **Strict object types** with `optional(type, default)` attributes instead of untyped `any`.
3. **Standardized labels/tags** merged in `locals.tf` (`managed_by = "terraform"`, `env`, `owner`, `cost_center`).
4. **Rich outputs** exposing `id`, `name`, `self_link`, and structured maps so downstream Terragrunt units never hardcode resource names.
5. **Native `tests/*.tftest.hcl`** proving both `plan` invariants and real `apply` behavior against `floci-gcp`.
