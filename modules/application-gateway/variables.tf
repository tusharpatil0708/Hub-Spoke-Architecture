
variable "application_gateway_name" {
  description = "Name of the Application Gateway"
  type        = string
}

variable "public_ip_name" {
  description = "Name of the Application Gateway public IP"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for Application Gateway"
  type        = string
}

variable "waf_policy_name" {
  description = "Name of the Web Application Firewall policy"
  type        = string
}

variable "subnet_id" {
  description = "Application Gateway subnet resource ID"
  type        = string
}

variable "backend_address_pool_name" {
  description = "Name of the Web VMSS backend pool"
  type        = string
}

variable "min_capacity" {
  description = "Minimum Application Gateway autoscale capacity"
  type        = number
}

variable "max_capacity" {
  description = "Maximum Application Gateway autoscale capacity"
  type        = number
}

variable "health_probe_host" {
  description = "Host header used by the Web VMSS health probe"
  type        = string
}

variable "health_probe_path" {
  description = "Health endpoint path on the Web VMSS"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
}

variable "backend_address_pool_ip_addresses" {
  description = "Private IP addresses of Web VMSS instances"
  type        = list(string)
  default     = []
}