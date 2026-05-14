terraform {
  required_version = ">= 1.5.0, < 2.0.0"

  backend "azurerm" {
    resource_group_name  = "rg-terraform-state-v2"
    storage_account_name = "tfstate1778666662"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
    use_oidc             = true
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.0"
    }
  }
}
