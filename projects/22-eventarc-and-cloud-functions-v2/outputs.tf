output "eventarc_trigger_id" {
  value = google_eventarc_trigger.pubsub_to_run.id
}

output "function_url" {
  value = google_cloudfunctions2_function.processor.url
}
