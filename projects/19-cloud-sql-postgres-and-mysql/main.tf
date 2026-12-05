# 1. PostgreSQL 18 Instance (Docker-backed postgres:18-alpine or mock mode)
resource "google_sql_database_instance" "orders_pg" {
  name                = "p19-orders-postgres"
  project             = var.project_id
  region              = var.region
  database_version    = "POSTGRES_18"
  deletion_protection = false

  settings {
    tier = "db-custom-1-3840"

    backup_configuration {
      enabled = true
    }

    user_labels = {
      engine     = "postgres"
      managed_by = "terraform"
    }
  }
}

resource "google_sql_database" "orders_db" {
  name     = "orders"
  project  = var.project_id
  instance = google_sql_database_instance.orders_pg.name
}

resource "google_sql_user" "orders_app" {
  name     = "orders_app"
  project  = var.project_id
  instance = google_sql_database_instance.orders_pg.name
  password = var.pg_app_password
}

# 2. Store connection metadata securely in Secret Manager
resource "google_secret_manager_secret" "db_dsn" {
  project   = var.project_id
  secret_id = "p19-orders-db-dsn"

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "db_dsn_v1" {
  secret = google_secret_manager_secret.db_dsn.id
  secret_data = format(
    "postgresql://%s:%s@%s:5432/%s",
    google_sql_user.orders_app.name,
    var.pg_app_password,
    google_sql_database_instance.orders_pg.connection_name,
    google_sql_database.orders_db.name
  )
}

# 3. Optional MySQL 8.4 Instance
resource "google_sql_database_instance" "legacy_mysql" {
  count = var.enable_mysql ? 1 : 0

  name                = "p19-legacy-mysql"
  project             = var.project_id
  region              = var.region
  database_version    = "MYSQL_8_4"
  deletion_protection = false

  settings {
    tier = "db-custom-1-3840"
  }
}
