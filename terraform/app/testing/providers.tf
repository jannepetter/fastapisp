terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "=5.15.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = "=2.14.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "=3.9.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id = var.SUBSCRIPTION_ID
}

provider "azapi" {
}

provider "azuread" {
}