output "bucket_name" {
  value = google_storage_bucket.app_data.name
}

output "topic_id" {
  value = google_pubsub_topic.state_demo.id
}
