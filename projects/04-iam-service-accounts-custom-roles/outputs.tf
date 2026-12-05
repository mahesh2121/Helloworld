output "service_account_emails" {
  value = { for k, sa in google_service_account.workloads : k => sa.email }
}

output "custom_role_id" {
  value = google_project_iam_custom_role.audit_reader.id
}
