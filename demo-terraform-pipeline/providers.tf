# https://www.terraform.io/language/modules/develop/providers#provider-version-constraints-in-modules
terraform {
  backend "azurerm" {
    container_name = "tfstate"
  }
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 2.96.0"
    }
  }
  required_version = ">= 1.1.7"
}

# Possible Terraform version constraints
#
# >= 1.2.0: version 1.2.0 or newer
# <= 1.2.0: version 1.2.0 or older
# ~> 1.2.0: any non-beta version >= 1.2.0 and < 1.3.0, e.g. 1.2.X
# ~> 1.2: any non-beta version >= 1.2.0 and < 2.0.0, e.g. 1.X.Y
# >= 1.0.0, <= 2.0.0: any version between 1.0.0 and 2.0.0 inclusive
#
# It's recommended for production to set versions to a fixed, single version.


provider "azurerm" {
  # The "feature" block is required for AzureRM provider 2.x. 
  # If you are using version 1.x, the "features" block is not allowed.
  features {}
}
