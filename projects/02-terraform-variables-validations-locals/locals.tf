locals {
  # Deterministic naming prefix prevents collisions across envs & projects
  name_prefix = "${var.project_id}-p02-${var.environment}"
  bucket_name = lower(replace("${local.name_prefix}-${var.bucket_spec.name_suffix}", "_", "-"))

  # Enforce mandatory governance labels while allowing safe overrides
  common_labels = merge(
    var.extra_labels,
    {
      env        = var.environment
      region     = var.region
      managed_by = "terraform"
      tutorial   = "project-02"
    }
  )

  # Environment-aware guard: never force_destroy prod buckets by default
  allow_force_destroy = var.environment != "prod"
}
