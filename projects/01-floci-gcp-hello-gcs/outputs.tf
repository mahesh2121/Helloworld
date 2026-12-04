output "bucket_name" {
  description = "Provisioned GCS bucket name."
  value       = google_storage_bucket.hello.name
}

output "bucket_url" {
  description = "gs:// URI of the bucket."
  value       = google_storage_bucket.hello.url
}

output "object_self_link" {
  description = "Self link of the uploaded welcome object."
  value       = google_storage_bucket_object.welcome.self_link
}
