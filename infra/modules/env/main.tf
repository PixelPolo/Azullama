resource "azurerm_container_app_environment" "env" {
  name                = var.name
  location            = var.location
  resource_group_name = var.rg_name
}