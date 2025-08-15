# Demo of a Terraform Pipeline

## Additional Documentation

- [Prerequisites](./docs/Bootstrapping.md)
- [Terraform](./docs/Terraform.md)
- [Terraform Testing](./docs/Testing.md)
- [Pipeline workflows used in this pipeline demo](./docs/Pipeline.md)


## Contribution

If you have a great idea, contact marc.buchardt@sartorius.com.

## Folder Structure

- `.docs` is only to document this repository.
- `_tests` hold the tests for Terraform.
- `environments` hold the environment configuration files.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.1.7 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | >= 2.96.0 |

## Providers

No providers.

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_resource_group"></a> [resource\_group](#module\_resource\_group) | git::https://sartorius@dev.azure.com/sartorius/glob_terraform/_git/tf-azurerm-atom-resource-group | 2.96.0.2766 |

## Resources

No resources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_environment"></a> [environment](#input\_environment) | (Required) Name of the environment. Selects the config file from /environments. | `string` | `"dev"` | no |

## Outputs

No outputs.
<!-- END_TF_DOCS -->