# Output stands for the outputs of the resource group module. 
# It allows other modules or the root module to access the name and location of the created resource group.
output "name" {
  value = azurerm_resource_group.rg.name
}

output "location" {
  value = azurerm_resource_group.rg.location
}
