resource "azurerm_container_app" "frontend" {
  name                         = var.name
  resource_group_name          = var.rg_name
  container_app_environment_id = var.env_id
  revision_mode                = "Single"

  template {
    container {
      name   = "frontend"
      image  = var.image
      cpu    = 0.5
      memory = "1Gi"
    }
  }

  ingress {
    external_enabled = true
    target_port      = 80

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
