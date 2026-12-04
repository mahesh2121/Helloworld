output "tenant_project_numbers" {
  value = {
    alpha = google_project.tenant_a.number
    beta  = google_project.tenant_b.number
  }
}

output "isolated_topic_ids" {
  value = {
    alpha = google_pubsub_topic.alpha_events.id
    beta  = google_pubsub_topic.beta_events.id
  }
}
