resource "random_integer" "counter" {
  min = 0
  max = 999
}

module "current_project" {
    source = "../../main/"

    resource_group_name = "rg-test-sag-pipeline-demo-terraform-weu-${random_integer.counter.result}"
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