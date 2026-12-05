output "datalake_buckets" {
  value = module.datalake.bucket_names
}

output "event_bus_topic" {
  value = module.event_bus.topic_id
}

output "event_bus_subscriptions" {
  value = module.event_bus.subscription_names
}
