variable "cluster_name" { type = string }
resource "google_monitoring_notification_channel" "k8s_sre" {
  display_name = "P44 GKE SRE Alerts (${var.cluster_name})"
  type         = "email"
  labels       = { email_address = "k8s-sre@example.local" }
}
output "channel_id" { value = google_monitoring_notification_channel.k8s_sre.id }
