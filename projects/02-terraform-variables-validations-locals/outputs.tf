output "computed_bucket_name" {
  value = google_storage_bucket.validated.name
}

output "effective_labels" {
  value = google_storage_bucket.validated.labels
}

output "force_destroy_enabled" {
  value = local.allow_force_destroy
}
