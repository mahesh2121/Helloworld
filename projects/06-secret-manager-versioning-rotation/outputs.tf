output "secret_resource_ids" {
  value = { for k, s in google_secret_manager_secret.app : k => s.id }
}

output "secret_version_names" {
  value = { for k, v in google_secret_manager_secret_version.initial : k => v.name }
}
