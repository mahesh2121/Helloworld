variable "project_id" { type = string }
variable "env" { type = string }
variable "alert_email" { type = string }

resource "google_monitoring_notification_channel" "email" {
  display_name = "p39-${var.env}-oncall"
  type         = "email"
  labels       = { email_address = var.alert_email }
}

output "channel_name" { value = google_monitoring_notification_channel.email.name }
