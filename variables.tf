variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "location" {
  description = "Azure deployment region"
  type        = string
}

variable "region_code" {
  description = "Short Azure region code used for naming"
  type        = string
}

variable "owner" {
  description = "Responsible project team"
  type        = string
}

variable "cost_center" {
  description = "Cost allocation category"
  type        = string
}


variable "hub_vnet_address_space" {
  description = "Address space for the Hub Virtual Network"
  type        = list(string)
}

variable "hub_subnets" {
  description = "Hub subnet names and CIDR address prefixes"
  type        = map(string)
}


variable "web_vnet_address_space" {
  description = "Address space for the Web Spoke Virtual Network"
  type        = list(string)
}

variable "web_subnet_name" {
  description = "Name of the Web Spoke subnet"
  type        = string
}

variable "web_subnet_address_prefix" {
  description = "Address prefix for the Web Spoke subnet"
  type        = string
}

variable "app_vnet_address_space" {
  description = "Address space for the App Spoke Virtual Network"
  type        = list(string)
}

variable "app_subnets" {
  description = "App Spoke subnet names and CIDR address prefixes"
  type        = map(string)
}

variable "db_vnet_address_space" {
  description = "Address space for the DB Spoke Virtual Network"
  type        = list(string)
}

variable "db_subnet_name" {
  description = "Name of the DB Private Endpoint subnet"
  type        = string
}

variable "db_subnet_address_prefix" {
  description = "Address prefix for the DB Private Endpoint subnet"
  type        = string
}

variable "allow_virtual_network_access" {
  description = "Allow private network access across VNet peerings"
  type        = bool
}

variable "allow_forwarded_traffic" {
  description = "Allow forwarded traffic across VNet peerings"
  type        = bool
}

variable "web_nsg_rules" {
  description = "Inbound rules for the Web Network Security Group"
  type = map(object({
    priority               = number
    direction              = string
    access                 = string
    protocol               = string
    source_address_prefix  = string
    destination_port_range = string
  }))
}

variable "app_nsg_rules" {
  description = "Inbound rules for the App Network Security Group"
  type = map(object({
    priority               = number
    direction              = string
    access                 = string
    protocol               = string
    source_address_prefix  = string
    destination_port_range = string
  }))
}

variable "db_nsg_rules" {
  description = "Inbound rules for the DB Network Security Group"
  type = map(object({
    priority               = number
    direction              = string
    access                 = string
    protocol               = string
    source_address_prefix  = string
    destination_port_range = string
  }))
}

variable "azure_monitor_destination_fqdns" {
  description = "Azure Monitor service FQDNs allowed through Azure Firewall"
  type        = list(string)
}

variable "key_vault_destination_fqdns" {
  description = "Key Vault FQDNs allowed through Azure Firewall"
  type        = list(string)
}

variable "outbound_source_addresses" {
  description = "Workload subnet CIDRs permitted to use approved outbound Firewall rules"
  type        = list(string)
}

variable "default_route_address_prefix" {
  description = "Default route destination for Internet-bound workload traffic"
  type        = string
}

variable "sql_database_sku_name" {
  description = "SKU name for the Azure SQL database"
  type        = string
}

variable "sql_database_max_size_gb" {
  description = "Maximum storage size of the Azure SQL database in GB"
  type        = number
}

variable "sql_admin_username" {
  description = "Administrator username for Azure SQL logical server"
  type        = string
}

variable "sql_admin_password" {
  description = "Administrator password for Azure SQL logical server"
  type        = string
  sensitive   = true
}

# ---------------------------------------------------
# VMSS Administrator Credentials
# ---------------------------------------------------

variable "vm_admin_username" {
  description = "Administrator username for Linux VM Scale Sets"
  type        = string
}

variable "vm_admin_password" {
  description = "Administrator password for Linux VM Scale Sets"
  type        = string
  sensitive   = true
}

variable "vmss_instance_count" {
  description = "Initial number of VMSS instances"
  type        = number
}

variable "app_vmss_vm_size" {
  description = "Azure VM size for App VMSS instances"
  type        = string
}

variable "web_vmss_vm_size" {
  description = "Azure VM size for Web VMSS instances"
  type        = string
}

variable "key_vault_allowed_ip_addresses" {
  description = "Public IP addresses allowed to access Azure Key Vault"
  type        = list(string)
}

variable "bastion_sku" {
  description = "Azure Bastion SKU"
  type        = string
}

variable "bastion_scale_units" {
  description = "Number of Bastion scale units"
  type        = number
}

variable "application_gateway_min_capacity" {
  description = "Minimum Application Gateway autoscale capacity"
  type        = number
}

variable "application_gateway_max_capacity" {
  description = "Maximum Application Gateway autoscale capacity"
  type        = number
}

variable "application_gateway_health_probe_host" {
  description = "Host header used by the Web VMSS health probe"
  type        = string
}

variable "application_gateway_health_probe_path" {
  description = "Health endpoint path on the Web VMSS"
  type        = string
}

variable "alert_email" {
  description = "Email receiver for Azure Monitor alerts"
  type        = string
  sensitive   = true
}

variable "enable_app_vmss_bootstrap" {
  description = "Enable App VMSS bootstrap only after Key Vault secrets are populated"
  type        = bool
  default     = false
}