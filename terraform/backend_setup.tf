# Resource Group for Terraform State
resource "azurerm_resource_group" "state_rg" {
  name     = "rg-terraform-state-v2"
  location = var.location
}

# Storage Account for Terraform State
resource "azurerm_storage_account" "state_sa" {
  name                     = "tfstate1778666662"
  resource_group_name      = azurerm_resource_group.state_rg.name
  location                 = azurerm_resource_group.state_rg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

/*
  lifecycle {
    prevent_destroy = true
  }
*/
}

# Blob Container for Terraform State
resource "azurerm_storage_container" "state_container" {
  name                  = "tfstate"
  storage_account_name  = azurerm_storage_account.state_sa.name
  container_access_type = "private"
}
