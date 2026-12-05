output "postgres_connection_name" {
  value = google_sql_database_instance.orders_pg.connection_name
}

output "postgres_database_name" {
  value = google_sql_database.orders_db.name
}

output "dsn_secret_id" {
  value = google_secret_manager_secret.db_dsn.id
}
