# ── 1. Declarative Zero-Downtime Rename (Terraform 1.1+) ─────────────────────
# If a prior state held `google_storage_bucket.legacy_uploads`, Terraform cleanly
# rewrites the state address without destroying or recreating the bucket!
moved {
  from = google_storage_bucket.legacy_uploads
  to   = google_storage_bucket.app_buckets["uploads"]
}

# ── 2. Declarative Non-Destructive Detach (Terraform 1.7+) ───────────────────
# Uncomment when transferring ownership of a resource to another Terragrunt unit
# without deleting the live GCP resource:
#
# removed {
#   from = google_pubsub_topic.events
#   lifecycle {
#     destroy = false
#   }
# }

# ── 3. Declarative Brownfield Import (Terraform 1.5+) ────────────────────────
# Create a bucket via curl first, then uncomment this block + target resource
# to bring it under Terraform management cleanly through PR review:
#
# import {
#   to = google_storage_bucket.imported_brownfield
#   id = "floci-local-p11-brownfield"
# }
