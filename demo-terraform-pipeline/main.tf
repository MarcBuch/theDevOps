module "resource_group" {
  source = "git::https://sartorius@dev.azure.com/sartorius/glob_terraform/_git/tf-azurerm-atom-resource-group?ref=2.96.0.2766"

  name     = lower(local.input.spec.resourceGroup.name)
  location = local.input.meta.location
  tags     = local.input.tags
}
