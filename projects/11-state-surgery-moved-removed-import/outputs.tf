output "bucket_names" {
  value = { for k, b in google_storage_bucket.app_buckets : k => b.name }
}

output "topic_id" {
  value = google_pubsub_topic.events.id
}
