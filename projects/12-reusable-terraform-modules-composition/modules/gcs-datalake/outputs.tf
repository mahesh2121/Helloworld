output "bucket_names" {
  value = { for k, b in google_storage_bucket.zone : k => b.name }
}

output "bucket_urls" {
  value = { for k, b in google_storage_bucket.zone : k => b.url }
}
