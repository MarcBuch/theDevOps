# Key Vault

[![Link to Terraform-KeyVault in Developer Platform, Component: Terraform-KeyVault](https://backstage.cloud.sartorius.com/api/badges/entity/default/component/Terraform-KeyVault/badge/pingback 'Link to Terraform-KeyVault in Developer Platform')](https://backstage.cloud.sartorius.com/catalog/default/component/terraform-keyvault) [![Entity lifecycle badge, lifecycle: production](https://backstage.cloud.sartorius.com/api/badges/entity/default/component/Terraform-KeyVault/badge/lifecycle 'Entity lifecycle badge')](https://backstage.cloud.sartorius.com/catalog/default/component/terraform-keyvault) [![Entity owner badge, owner: group:GLOB_S_IT-SW-Enabling_OC](https://backstage.cloud.sartorius.com/api/badges/entity/default/component/Terraform-KeyVault/badge/owner 'Entity owner badge')](https://backstage.cloud.sartorius.com/catalog/default/component/terraform-keyvault)

This Terraform module captures the repetitive code used to create a Key Vault on Azure.

## Cloud Center of Excellence Guidelines

If you want to use this module, please be compliant with the CCoE.

- [Naming Convention](https://wiki.sartorius.com/display/CO/Annex+II+-+Naming+Convention)
- [Resource Tagging](https://wiki.sartorius.com/display/CO/Annex+I+-+Resource+Tagging+Guidelines)

## Usage

```hcl
module "key_vault" {
  source  = "brm.sartorius.com/terraform__modules/key-vault/azurerm"
  version = "1.7.0"

  key_vault_name = "kvdevsagtest123"
  resource_group_name = azurerm_resource_group.this.name
}
```

## Access Control

By default, RBAC should be prefered. But for compatability with older deployments, access policies can be enabled by setting `enable_rbac_authorization` to `false`.

## Network Security

There are a couple considerations to make while deploying a Key Vault.

- **By default**, the Key Vault has public access disabled and requires whitelisting.
- Incorporate the Key Vault into a private network with VNet Integration.
- Make the active decision, to make the KV public.

### Example for a VNet Integration

```hcl
module "key_vault" {
  source = "brm.sartorius.com/terraform__modules/key-vault/azurerm"
  version = "1.7.0"

  key_vault_name = "kvdevsagtest123"
  resource_group_name = azurerm_resource_group.this.name

  enable_private_endpoint = true
  subnet_id = azurerm_subnet.this.id
}
```

## Use Artifactory as Terraform Registry

Please refer to this guide: [Sharepoint O365_DevOps - How-to: Use Artifactory as Terraform Registry](https://sartorius.sharepoint.com/sites/O365_DevOps/SitePages/BRM-Server---How-to--Use-Artifactory-as-Terraform-Registry.aspx)

## Contributing

Please check the [Contributing Guidelines](.azuredevops/contributing.md) for any improvments to this repository.

<!-- BEGIN_TF_DOCS -->

## Requirements

| Name                                                                     | Version  |
| ------------------------------------------------------------------------ | -------- |
| <a name="requirement_terraform"></a> [terraform](#requirement_terraform) | >= 1.1.5 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement_azurerm)       | >= 3.0.0 |

## Providers

| Name                                                         | Version  |
| ------------------------------------------------------------ | -------- |
| <a name="provider_azurerm"></a> [azurerm](#provider_azurerm) | >= 3.0.0 |

## Modules

No modules.

## Resources

| Name                                                                                                                              | Type        |
| --------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| [azurerm_key_vault.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault)               | resource    |
| [azurerm_key_vault_secret.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/key_vault_secret) | resource    |
| [azurerm_private_endpoint.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource    |
| [azurerm_role_assignment.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment)   | resource    |
| [azurerm_client_config.current](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/client_config) | data source |

## Inputs

| Name                                                                                                            | Description                                                                         | Type          | Default           | Required |
| --------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------- | ------------- | ----------------- | :------: |
| <a name="input_enable_private_endpoint"></a> [enable_private_endpoint](#input_enable_private_endpoint)          | (Optional) Can be used to disable private endpoint.                                 | `bool`        | `false`           |    no    |
| <a name="input_enable_rbac_authorization"></a> [enable_rbac_authorization](#input_enable_rbac_authorization)    | (Optional) Can be used to disable rbac authorization.                               | `bool`        | `true`            |    no    |
| <a name="input_key_vault_name"></a> [key_vault_name](#input_key_vault_name)                                     | (Required) The name of the Key Vault.                                               | `string`      | n/a               |   yes    |
| <a name="input_location"></a> [location](#input_location)                                                       | (Optional) Name of the Azure region to deploy to.                                   | `string`      | `"West Europe"`   |    no    |
| <a name="input_network_bypass"></a> [network_bypass](#input_network_bypass)                                     | (Optional) specifies which traffic can bypass network rules.                        | `string`      | `"AzureServices"` |    no    |
| <a name="input_network_default_action"></a> [network_default_action](#input_network_default_action)             | (Optional) specifies the default action to use when no rules match                  | `string`      | `"Deny"`          |    no    |
| <a name="input_network_ip_rules"></a> [network_ip_rules](#input_network_ip_rules)                               | (Optional) IP Adresses or CIDR blocks which should be able to access the Key Vault. | `list(any)`   | `[]`              |    no    |
| <a name="input_network_subnet_ids"></a> [network_subnet_ids](#input_network_subnet_ids)                         | (Optional) Subnet IDs which should be able to access the Key Vault.                 | `list(any)`   | `[]`              |    no    |
| <a name="input_purge_protection_enabled"></a> [purge_protection_enabled](#input_purge_protection_enabled)       | (Optional) Specifies whether purge protection should be enabled                     | `bool`        | `false`           |    no    |
| <a name="input_resource_group_name"></a> [resource_group_name](#input_resource_group_name)                      | (Required) The name of the resource group in which the Key Vault should be created. | `string`      | n/a               |   yes    |
| <a name="input_secrets"></a> [secrets](#input_secrets)                                                          | (Optional) A list of secrets to create in the Key Vault.                            | `map(string)` | `{}`              |    no    |
| <a name="input_soft_delete_retention_days"></a> [soft_delete_retention_days](#input_soft_delete_retention_days) | (Optional) Specifies the number of days that itmes should be retained.              | `number`      | `7`               |    no    |
| <a name="input_subnet_id"></a> [subnet_id](#input_subnet_id)                                                    | (Optional) The ID of the subnet in which the Key Vault should be deployed.          | `string`      | `null`            |    no    |
| <a name="input_tags"></a> [tags](#input_tags)                                                                   | (Optional) Tags for the Key Vault.                                                  | `map(any)`    | `{}`              |    no    |

## Outputs

| Name                                                           | Description |
| -------------------------------------------------------------- | ----------- |
| <a name="output_id"></a> [id](#output_id)                      | n/a         |
| <a name="output_vault_uri"></a> [vault_uri](#output_vault_uri) | n/a         |

<!-- END_TF_DOCS -->
