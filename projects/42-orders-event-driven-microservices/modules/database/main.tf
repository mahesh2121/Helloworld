variable "project_id" { type = string }
variable "region" { type = string }

resource "google_sql_database_instance" "orders_pg" {
  name                = "p42-orders-pg"
  project             = var.project_id
  region              = var.region
  database_version    = "POSTGRES_18"
  deletion_protection = false
  settings { tier = "db-custom-1-3840" }
}
resource "google_sql_database" "orders" {
  name     = "orders"
  project  = var.project_id
  instance = google_sql_database_instance.orders_pg.name
}
resource "google_sql_user" "app" {
  name     = "orders_svc"
  project  = var.project_id
  instance = google_sql_database_instance.orders_pg.name
  password = "floci-orders-pg-2026"
}

output "connection_name" { value = google_sql_database_instance.orders_pg.connection_name }
