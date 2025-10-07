terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "4.46.0"
    }
  }
  backend "azurerm" {
    storage_account_name = "storageaccali5d2af0428b"
    container_name       = "terraformstate9fee078d29"
    resource_group_name  = "ali-rg-for-storage-acc"
    key                  = "terraform.tfstate"
  }
}
data "azurerm_client_config" "current" {}

provider "azurerm" {
  subscription_id = var.ARM_SUBSCRIPTION_ID
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}
