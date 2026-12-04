# 04 — Terragrunt Expert Patterns (Modern Terragrunt 1.x)

Terragrunt solves Terraform's three hardest enterprise problems at scale: **keeping backends/providers DRY**, **isolating blast radius into small units**, and **orchestrating cross-unit dependency DAGs across environments**.

---

## 1. Modern Terragrunt 1.x Conventions Used Throughout This Tutorial

| Legacy Pattern (Avoid) | Modern Terragrunt 1.x Expert Pattern (Used Here) |
|---|---|
| Root file named `terragrunt.hcl` | Root file named **`root.hcl`** (`find_in_parent_folders("root.hcl")`) |
| `terragrunt run-all apply` | **`terragrunt run --all apply`** |
| `skip = true` | **`exclude { if = ...; actions = ["all"] }`** |
| `retryable_errors = [...]` | **`errors { retry "..." { ... } }`** |
| Copy-pasting unit folders per env | **Terragrunt Stacks (`terragrunt.stack.hcl`)** + Catalog (`units/`, `stacks/`) |
| Re-downloading providers per unit | **`TG_PROVIDER_CACHE=1`** built-in cache server |

---

## 2. The 4-Layer Hierarchy (Enterprise Live Repo Pattern)

```text
live/
├── root.hcl                  # Provider generation, GCS backend generation, global hooks
├── _envcommon/               # Reusable partial unit definitions (source + shared defaults)
│   ├── storage.hcl
│   └── pubsub.hcl
└── dev/
    ├── env.hcl               # Environment locals: env = "dev", project_id, labels
    └── us-central1/
        ├── region.hcl        # Region locals: region = "us-central1"
        ├── iam/terragrunt.hcl
        ├── storage/terragrunt.hcl
        └── app/terragrunt.hcl
```

Each leaf `terragrunt.hcl` stays tiny (~15–30 lines), declarative, and crystal clear!

---

## 3. Dependency DAGs & `mock_outputs`

When Unit B (`app`) depends on Unit A (`iam`), a brand-new environment fails `terragrunt run --all plan` unless Unit B defines `mock_outputs`:

```hcl
dependency "iam" {
  config_path = "../iam"

  mock_outputs = {
    service_account_email = "mock-sa@floci-local.iam.gserviceaccount.com"
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan", "destroy"]
  mock_outputs_merge_strategy_with_state  = "shallow"
}
```

**Why `mock_outputs_allowed_terraform_commands` matters:** You NEVER want mock outputs silently leaking into a real `apply`! Restricting mocks to `["validate", "plan", "destroy"]` guarantees `apply` always consumes real outputs from Unit A's state.

---

## 4. Terragrunt 1.x Explicit Stacks (`terragrunt.stack.hcl`)

Terragrunt Stacks eliminate directory-tree sprawl with four clean abstraction tiers:
1. **`modules/`** — Pure Terraform modules (reusable, provider-agnostic).
2. **`units/`** — Thin Terragrunt wrappers wiring a module's source and dependencies.
3. **`stacks/`** — Composed blueprints declaring multiple `unit` blocks in `terragrunt.stack.hcl`.
4. **`live/<env>/`** — Environment entrypoint invoking stacks with environment-specific `values`.

Workflow:
```bash
terragrunt stack generate      # Materializes .terragrunt-stack/
terragrunt stack run plan      # Plans all units in DAG order
terragrunt stack run apply     # Applies all units in DAG order
```

---

## 5. Blast-Radius & CI/CD Discipline
- **Small units, small state files:** Keep IAM, networking, data stores, and apps in separate state files so an app deploy can never accidentally destroy a Cloud SQL database.
- **Use `--queue-strict-include` / `--queue-include-dir`** in CI to scope `run --all` strictly to changed directories.
- **Never commit `.terragrunt-cache/` or generated `provider.tf` / `backend.tf`** — treat them as ephemeral build artifacts.
