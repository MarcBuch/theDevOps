variable "resource_group_name" {
  description = "(Required) The name of the resource group in which the Key Vault should be created."
  type        = string
}

variable "key_vault_name" {
  description = "(Required) The name of the Key Vault."
  type        = string
}

variable "location" {
  description = "(Optional) Name of the Azure region to deploy to."
  type        = string
  default     = "West Europe"
}

variable "tags" {
  description = "(Optional) Tags for the Key Vault."
  type        = map(any)
  default     = {}
}

variable "soft_delete_retention_days" {
  description = "(Optional) Specifies the number of days that itmes should be retained."
  type        = number
  default     = 7
}

variable "purge_protection_enabled" {
  description = "(Optional) Specifies whether purge protection should be enabled"
  type        = bool
  default     = false
}

variable "network_bypass" {
  description = "(Optional) specifies which traffic can bypass network rules."
  type        = string
  default     = "AzureServices"
}

variable "network_default_action" {
  description = "(Optional) specifies the default action to use when no rules match"
  type        = string
  default     = "Deny"
}

variable "network_ip_rules" {
  description = "(Optional) IP Adresses or CIDR blocks which should be able to access the Key Vault."
  type        = list(any)
  default     = []
}

variable "network_subnet_ids" {
  description = "(Optional) Subnet IDs which should be able to access the Key Vault."
  type        = list(any)
  default     = []
}

variable "secrets" {
  description = "(Optional) A list of secrets to create in the Key Vault."
  type        = map(string)
  default     = {}
}

# Added for compatability with access_policies
variable "enable_rbac_authorization" {
  description = "(Optional) Can be used to disable rbac authorization."
  type        = bool
  default     = true
}

# Configure private endpoint
variable "enable_private_endpoint" {
  description = "(Optional) Can be used to disable private endpoint."
  type        = bool
  default     = false
}
variable "subnet_id" {
  description = "(Optional) The ID of the subnet in which the Key Vault should be deployed."
  type        = string
  default     = null
}