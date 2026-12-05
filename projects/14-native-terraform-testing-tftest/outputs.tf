output "bucket_name" {
  value = google_storage_bucket.service.name
}

output "topic_name" {
  value = google_pubsub_topic.service_events.name
}
