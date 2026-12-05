locals {
  # Flatten map-of-lists into deterministic map keyed by "<sa_key>|<role>"
  sa_role_pairs = merge([
    for sa_key, sa in var.service_accounts : {
      for role in sa.roles :
      "${sa_key}|${role}" => {
        sa_key = sa_key
        role   = role
      }
    }
  ]...)
}
