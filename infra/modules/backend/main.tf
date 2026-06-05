resource "azurerm_container_app" "backend" {
  name                         = var.name
  resource_group_name          = var.rg_name
  container_app_environment_id = var.env_id
  revision_mode                = "Single"

  template {
    container {
      name   = "backend"
      image  = var.image
      cpu    = 2.0
      memory = "4Gi"

      env {
        name  = "COSMOS_ENDPOINT"
        value = var.cosmos_endpoint
      }

      env {
        name  = "COSMOS_KEY"
        value = var.cosmos_key
      }
    }
  }

  ingress {
    external_enabled = true
    target_port      = 3000

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  registry {
    server               = var.acr_login_server
    username             = var.acr_username
    password_secret_name = "acr-password"
  }

  secret {
    name  = "acr-password"
    value = var.acr_password
  }
}