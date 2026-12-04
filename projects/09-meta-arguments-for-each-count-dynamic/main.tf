# EXPERT PATTERN: for_each over a map gives stable resource addresses like
# google_storage_bucket.tiers["curated"]. Removing "raw" NEVER recreates "curated"!
resource "google_storage_bucket" "tiers" {
  for_each = var.buckets

  name                        = "${var.project_id}-p09-${each.key}"
  location                    = "US"
  storage_class               = each.value.storage_class
  force_destroy               = true
  uniform_bucket_level_access = true

  versioning {
    enabled = each.value.versioning
  }

  dynamic "lifecycle_rule" {
    for_each = each.value.lifecycle_rules
    iterator = rule

    content {
      condition {
        age = rule.value.age_days
      }
      action {
        type          = rule.value.action_type
        storage_class = rule.value.action_type == "SetStorageClass" ? rule.value.storage_class : null
      }
    }
  }

  # Emit cors block ONLY when cors_origins is non-empty
  dynamic "cors" {
    for_each = length(each.value.cors_origins) > 0 ? [1] : []

    content {
      origin          = each.value.cors_origins
      method          = ["GET", "HEAD"]
      response_header = ["Content-Type"]
      max_age_seconds = 1800
    }
  }

  labels = {
    tier       = each.key
    managed_by = "terraform"
  }
}

# SAFE count PATTERN: binary feature flag (0 or 1)
resource "google_storage_bucket" "audit_optional" {
  count = var.enable_audit_bucket ? 1 : 0

  name                        = "${var.project_id}-p09-audit-log"
  location                    = "US"
  force_destroy               = true
  uniform_bucket_level_access = true
}
