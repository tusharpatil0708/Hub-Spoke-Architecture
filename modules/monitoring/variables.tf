variable "name" {
  description = "Name of the Log Analytics Workspace"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for monitoring resources"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "sku" {
  description = "Log Analytics Workspace SKU"
  type        = string
}

variable "retention_in_days" {
  description = "Workspace data retention period"
  type        = number
}

variable "daily_quota_gb" {
  description = "Daily data ingestion quota in GB"
  type        = number
}

variable "firewall_resource_id" {
  description = "Resource ID of the Azure Firewall"
  type        = string
}

variable "application_gateway_resource_id" {
  description = "Resource ID of the Azure Application Gateway"
  type        = string
}

variable "web_vmss_id" {
  description = "Resource ID of the Web Virtual Machine Scale Set"
  type        = string
}

variable "app_vmss_id" {
  description = "Resource ID of the Application Virtual Machine Scale Set"
  type        = string
}

variable "alert_email" {
  description = "Email receiver for Azure Monitor alerts"
  type        = string
  sensitive   = true
}

variable "name_prefix" {
  description = "Naming prefix for monitoring resources"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}