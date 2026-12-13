
variable "sql_server_name" {
  description = "Name of the Azure SQL logical server"
  type        = string
}

variable "sql_database_name" {
  description = "Name of the Azure SQL database"
  type        = string
}

variable "location" {
  description = "Azure region for SQL resources"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for SQL resources"
  type        = string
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

variable "private_endpoint_name" {
  description = "Name of the SQL Private Endpoint"
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Resource ID of the DB Private Endpoint subnet"
  type        = string
}

variable "app_vnet_id" {
  description = "Resource ID of the App Spoke VNet"
  type        = string
}

variable "db_vnet_id" {
  description = "Resource ID of the DB Spoke VNet"
  type        = string
}

variable "private_dns_zone_name" {
  description = "Private DNS zone for Azure SQL"
  type        = string
  default     = "privatelink.database.windows.net"
}

variable "name_prefix" {
  description = "Naming prefix used for SQL-related resources"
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

variable "tags" {
  description = "Tags applied to SQL resources"
  type        = map(string)
}

variable "hub_vnet_id" {
  description = "Resource ID of the Hub VNet hosting Azure Firewall DNS Proxy"
  type        = string
}