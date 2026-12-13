
variable "key_vault_name" {
  description = "Globally unique Azure Key Vault name"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group hosting the Key Vault"
  type        = string
}

variable "tenant_id" {
  description = "Azure tenant ID"
  type        = string
}

variable "allowed_ip_addresses" {
  description = "Public IP addresses allowed to access Key Vault"
  type        = list(string)
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
}