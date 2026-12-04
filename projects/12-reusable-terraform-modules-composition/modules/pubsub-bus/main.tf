resource "google_pubsub_topic" "this" {
  name   = var.topic_name
  labels = merge(var.labels, { managed_by = "terraform" })
}

resource "google_pubsub_subscription" "subs" {
  for_each = toset(var.subscriptions)

  name                 = "${var.topic_name}-${each.key}"
  topic                = google_pubsub_topic.this.id
  ack_deadline_seconds = 30
}

resource "google_pubsub_topic_iam_member" "pub" {
  topic  = google_pubsub_topic.this.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:${var.publisher_sa_email}"
}

resource "google_pubsub_subscription_iam_member" "sub" {
  for_each = google_pubsub_subscription.subs

  subscription = each.value.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${var.subscriber_sa_email}"
}
