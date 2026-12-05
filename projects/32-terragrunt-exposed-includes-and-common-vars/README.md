# Project 32 — Exposed Includes & `_envcommon/*.hcl` (`merge_strategy = "deep"`)

## Learning Objectives
- Separate **global plumbing** (`root.hcl`) from **service-level defaults** (`_envcommon/pubsub-service.hcl`) using multiple named `include` blocks.
- Master `expose = true` and `merge_strategy = "deep"` so child environments can add keys to `inputs.labels` without clobbering inherited map keys!

## Commands to Run Locally
```bash
source ../../scripts/env.sh
../../scripts/bootstrap-state-bucket.sh

# Inspect rendered deep-merged config before applying!
(cd live/prod/notifications && terragrunt render --json | jq '.inputs')

# Apply dev and prod
(cd live/dev/notifications  && terragrunt apply -auto-approve)
(cd live/prod/notifications && terragrunt apply -auto-approve)
```

## Expert Solution Points
- **Shallow vs Deep Merge Trap**: By default (`merge_strategy = "shallow"`), specifying `inputs = { labels = { sla = "99-95" } }` in a leaf unit **completely replaces** the `labels` map from `_envcommon`! Setting `merge_strategy = "deep"` preserves inherited map keys while layering environment overrides cleanly.
- **Debugging with `terragrunt render`**: Whenever a deep-merged unit behaves unexpectedly, `terragrunt render --json` prints the exact resolved `inputs`, `source`, and `dependencies`!

## Cleanup
```bash
(cd live/dev/notifications  && terragrunt destroy -auto-approve)
(cd live/prod/notifications && terragrunt destroy -auto-approve)
```
