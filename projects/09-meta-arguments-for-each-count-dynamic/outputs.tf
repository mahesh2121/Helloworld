output "bucket_urls" {
  value = { for k, b in google_storage_bucket.tiers : k => b.url }
}

output "audit_bucket_url" {
  # Safe indexing for count-based optional resources via one()
  value = one(google_storage_bucket.audit_optional[*].url)
}
