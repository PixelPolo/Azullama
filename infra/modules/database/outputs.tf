output "endpoint" {
  value = azurerm_cosmosdb_account.db.endpoint
}

output "key" {
  value = azurerm_cosmosdb_account.db.primary_key
}