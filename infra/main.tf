provider "azurerm" {
  features {}
}

# Resource Group
module "rg" {
  source   = "./modules/rg"
  name     = "rg-azullama"
  location = "northeurope"
}

# Container Registry
module "acr" {
  source   = "./modules/acr"
  name     = "acrazullama"
  rg_name  = module.rg.name
  location = module.rg.location
}

# Container Apps Environment
module "env" {
  source   = "./modules/env"
  name     = "env-azullama"
  location = module.rg.location
  rg_name  = module.rg.name
}

# Cosmos DB
module "database" {
  source   = "./modules/database"
  name     = "cosmosdb-azullama"
  location = module.rg.location
  rg_name  = module.rg.name
}

# Backend Container App
module "backend" {
  source = "./modules/backend"

  name    = "backend-azullama"
  rg_name = module.rg.name
  env_id  = module.env.id

  image = "${module.acr.login_server}/backend:latest"

  acr_login_server = module.acr.login_server
  acr_username     = module.acr.username
  acr_password     = module.acr.password

  # Connexion Cosmos DB
  cosmos_endpoint = module.database.endpoint
  cosmos_key      = module.database.key
}

module "frontend" {
  source = "./modules/frontend"

  name    = "frontend-azullama"
  rg_name = module.rg.name
  env_id  = module.env.id

  image = "${module.acr.login_server}/frontend:latest"

  acr_login_server = module.acr.login_server
  acr_username     = module.acr.username
  acr_password     = module.acr.password
}