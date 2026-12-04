variable "project_id" { type = string }
variable "account_id" { type = string }
resource "google_service_account" "this" {
  account_id   = var.account_id
  display_name = "P30 DAG Service Account"
}
output "email" { value = google_service_account.this.email }
