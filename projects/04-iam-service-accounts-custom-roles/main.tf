# 1. Workload Service Accounts
resource "google_service_account" "workloads" {
  for_each = var.service_accounts

  account_id   = "p04-${each.key}"
  display_name = each.value.display_name
  description  = each.value.description
}

# 2. Least-Privilege Custom Project Role
resource "google_project_iam_custom_role" "audit_reader" {
  role_id     = "p04AuditStorageReader"
  title       = "P04 Audit Storage Reader"
  description = "Custom least-privilege role allowing only object get/list without IAM reads."
  stage       = "GA"
  permissions = [
    "storage.buckets.get",
    "storage.objects.get",
    "storage.objects.list",
  ]
}

# 3. Additive Project IAM Members (flattening pattern)
resource "google_project_iam_member" "workload_roles" {
  for_each = local.sa_role_pairs

  project = var.project_id
  role    = each.value.role
  member  = "serviceAccount:${google_service_account.workloads[each.value.sa_key].email}"
}

# 4. Bind the Custom Role to orders-worker
resource "google_project_iam_member" "audit_custom_binding" {
  project = var.project_id
  role    = google_project_iam_custom_role.audit_reader.id
  member  = "serviceAccount:${google_service_account.workloads["orders-worker"].email}"
}
