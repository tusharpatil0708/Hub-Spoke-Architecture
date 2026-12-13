
variable "firewall_name" {
  description = "Name of the Azure Firewall"
  type        = string
}

variable "firewall_policy_name" {
  description = "Name of the Azure Firewall Policy"
  type        = string
}

variable "public_ip_name" {
  description = "Name of the Azure Firewall Public IP"
  type        = string
}

variable "location" {
  description = "Azure region for the Firewall resources"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group containing the Firewall resources"
  type        = string
}

variable "firewall_subnet_id" {
  description = "Resource ID of the AzureFirewallSubnet"
  type        = string
}

variable "tags" {
  description = "Tags assigned to the Firewall resources"
  type        = map(string)
}

variable "outbound_source_addresses" {
  description = "Source subnet CIDRs allowed to access approved outbound destinations"
  type        = list(string)
}
variable "web_subnet_address_prefix" {
  description = "CIDR address prefix of the Web workload subnet"
  type        = string
}

variable "app_subnet_address_prefix" {
  description = "CIDR address prefix of the App workload subnet"
  type        = string
}

variable "sql_private_endpoint_ip" {
  description = "Private IP address of Azure SQL Private Endpoint"
  type        = string
}

variable "ilb_frontend_private_ip" {
  description = "Private IP address of the application Internal Load Balancer"
  type        = string
}

variable "azure_monitor_destination_fqdns" {
  description = "FQDNs required for Azure Monitor Agent and Log Analytics connectivity"
  type        = list(string)

  validation {
    condition     = length(var.azure_monitor_destination_fqdns) > 0
    error_message = "At least one Azure Monitor destination FQDN must be provided."
  }
}

variable "key_vault_destination_fqdns" {
  description = "Azure Key Vault FQDNs permitted for outbound secret retrieval"
  type        = list(string)

  validation {
    condition     = length(var.key_vault_destination_fqdns) > 0
    error_message = "At least one Key Vault destination FQDN must be provided."
  }
}