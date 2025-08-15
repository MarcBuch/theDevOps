resource "random_integer" "counter" {
  min = 0
  max = 999
}

resource "azurerm_resource_group" "this" {
  name     = "rg-test-key-vault-${random_integer.counter.result}"
  location = "West Europe"

  tags = {
    Owner               = "Owner"
    Environment         = "Prod"
    CostCenter          = "123"
    ManagedBy           = "Managed"
    CreationDate        = "11.02.2022"
    OwnerEmail          = "owner@email.com"
    DataSensitivity     = "Confidential"
    BusinessCriticality = "BusinessOperational"
  }
}

data "azurerm_client_config" "current" {
}

module "key_vault" {
  source = "../../"

  resource_group_name = azurerm_resource_group.this.name

  key_vault_name = "kv-test-sag-kv-${random_integer.counter.result}"

  tags = {
    Owner               = "Owner"
    Environment         = "Prod"
    CostCenter          = "123"
    ManagedBy           = "Managed"
    CreationDate        = "11.02.2022"
    OwnerEmail          = "owner@email.com"
    DataSensitivity     = "Confidential"
    BusinessCriticality = "BusinessOperational"
  }
}

provider "azurerm" {
  # The "feature" block is required for AzureRM provider 2.x. 
  # If you are using version 1.x, the "features" block is not allowed.
  features {}
}

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "3.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">=3.1.2"
    }
  }
  required_version = ">= 1.1.5"
}
