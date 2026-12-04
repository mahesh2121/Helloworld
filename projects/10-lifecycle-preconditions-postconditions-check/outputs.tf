output "bucket_url" {
  value = google_storage_bucket.guarded.url
}

output "config_epoch" {
  value = terraform_data.config_epoch.output
}
