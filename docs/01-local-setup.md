# 01 — Complete Local Setup Guide (Floci-GCP + Terraform + Terragrunt)

This guide walks you through setting up a **100% local, zero-billing Google Cloud Platform (GCP) lab** powered by [`floci-gcp`](https://github.com/floci-io/floci-gcp), Terraform (or OpenTofu), and Terragrunt.

---

## 1. Prerequisites

| Tool | Recommended Version | Install Command (macOS / Linux) |
|---|---|---|
| Docker + Compose v2 | Docker 24+ | Docker Desktop / OrbStack / Colima / Docker Engine |
| Terraform (or OpenTofu) | Terraform `>= 1.9` (or OpenTofu `>= 1.8`) | `brew install terraform` / HashiCorp APT repo |
| Terragrunt | Terragrunt `>= 1.0` (supports `root.hcl`, `exclude`, `errors`, `terragrunt.stack.hcl`) | `brew install terragrunt` / GitHub Releases |
| `curl` & `jq` | Any recent version | `brew install jq` / `apt install jq curl` |
| `gcloud` CLI *(optional)* | Latest | Helpful for inspecting emulated resources |

---

## 2. Start `floci-gcp` Locally

### Option A — Full Mode (Real Docker-Backed Cloud Run, Cloud SQL, GKE, BigQuery, Kafka)

```bash
docker compose up -d
# Optional: include the Floci Web UI on http://localhost:4500
docker compose --profile ui up -d
```

### Option B — Lightweight Mock Mode (Ideal for Low-RAM Machines & Fast CI)

If you don't want `floci-gcp` to pull and spawn sidecar containers (`postgres`, `rancher/k3s`, `floci-duck`, `redpanda`, `nginx`), use the mock override:

```bash
docker compose -f docker-compose.yml -f docker-compose.mock.yml up -d
```

All Terraform and Terragrunt `plan`, `apply`, and `destroy` workflows still work identically against the control-plane APIs!

### Option C — Via the Official `floci-cli`

```bash
curl -fsSL https://floci.io/install.sh | sh
floci gcp start
eval $(floci gcp env)
```

---

## 3. Load Your Local Shell Environment

Always source `scripts/env.sh` in your working terminal:

```bash
source scripts/env.sh
```

What this configures:
1. **`GOOGLE_OAUTH_ACCESS_TOKEN="floci-local-mock-token"`** — Satisfies the `hashicorp/google` provider's auth check without requiring real GCP ADC or a service account JSON key. `floci-gcp` ignores cryptographic token validation by default.
2. **`GOOGLE_CLOUD_PROJECT="floci-local"`** — Matches `floci-gcp`'s default multi-tenant project boundary.
3. **`STORAGE_EMULATOR_HOST`, `PUBSUB_EMULATOR_HOST`, `FIRESTORE_EMULATOR_HOST`, `SECRET_MANAGER_EMULATOR_HOST`** — Points standard GCP SDKs and `gcloud` at single port `4588`.
4. **`TG_PROVIDER_CACHE=1` + `TF_PLUGIN_CACHE_DIR`** — Prevents downloading the ~150 MB `hashicorp/google` provider 50 separate times across Projects 01–50!

---

## 4. Verify Health & Bootstrap the State Bucket

```bash
make health
make bootstrap
```

Expected output from `make bootstrap`:
```text
Created versioned state bucket: gs://floci-local-tfstate
```

---

## 5. GKE Host-Mode Routing (`container.localhost`)

On Linux (`systemd-resolved`) and macOS, `container.localhost` automatically resolves to `127.0.0.1`.
If you are on Windows/WSL or a Linux distribution without wildcard `*.localhost` resolution, add one line to `/etc/hosts` before running Projects **21**, **44**, or **50**:

```text
127.0.0.1 container.localhost localhost.floci.io
```

---

## 6. Storage Modes & Resetting State

`docker-compose.yml` uses `FLOCI_GCP_STORAGE_MODE: hybrid`, which keeps fast in-memory reads while flushing state to `./data` every 5 seconds so your infrastructure survives restarts.

| Mode | Durability | Best For |
|---|---|---|
| `memory` | Lost on container stop | Ephemeral CI runs |
| `hybrid` | Async disk flush every 5s | Local Terraform/Terragrunt dev (default here) |
| `persistent` | Synchronous disk writes | Strict persistence |
| `wal` | Write-ahead log on every mutation | Crash-safe persistence |

To wipe all local emulator state and start fresh at any time:

```bash
make reset
```
