# Create CloudSQL PostgreSQL instance
resource "google_sql_database_instance" "main" {
  name             = "csql-postgress-${var.environment}"
  region           = var.region
  database_version = "POSTGRES_17"

  settings {
    edition                     = "ENTERPRISE"
    tier                        = var.csql_tier
    deletion_protection_enabled = var.csql_deletion_protection
    availability_type           = "ZONAL"
    pricing_plan                = "PER_USE"
    disk_autoresize             = true
    disk_size                   = var.csql_disk_size
    disk_type                   = "PD_SSD"

    maintenance_window {
      day  = 7
      hour = 0
    }

    # IP Configuration
    ip_configuration {
      ipv4_enabled    = false
      private_network = module.gcp-network.network_id

      dynamic "authorized_networks" {
        for_each = var.authorized_networks
        content {
          name  = authorized_networks.value.name
          value = authorized_networks.value.ip_value
        }
      }
    }

    # Backup Configuration
    backup_configuration {
      enabled                        = true
      location                       = var.region
      start_time                     = "09:05"
      transaction_log_retention_days = 7
    }

    # Database flags
    dynamic "database_flags" {
      for_each = [
        { name = "max_connections", value = "400" },
        { name = "max_prepared_transactions", value = "64" },
        { name = "cloudsql.iam_authentication", value = "on" },
        { name = "cloudsql.enable_pgaudit", value = "on" },
        { name = "cloudsql.enable_pglogical", value = "on" },
        { name = "cloudsql.logical_decoding", value = "on" },
      ]
      content {
        name  = database_flags.value.name
        value = database_flags.value.value
      }
    }

    # Location preference
    location_preference {
      zone = var.zone
    }

    # Labels
    user_labels = {
      goog-dms-instance = "true"
    }
  }

  depends_on = [
    time_sleep.wait_for_enabled_apis,
    google_service_networking_connection.default
  ]
}
