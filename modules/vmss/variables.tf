
variable "vmss_name" {
  description = "Name of the Virtual Machine Scale Set"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the VMSS"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where VMSS instances will be deployed"
  type        = string
}

variable "vm_size" {
  description = "Azure VM size"
  type        = string
}

variable "instance_count" {
  description = "Initial number of VMSS instances"
  type        = number
}

variable "admin_username" {
  description = "Linux VM administrator username"
  type        = string
}

variable "admin_password" {
  description = "Linux VM administrator password"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
}

variable "load_balancer_backend_address_pool_ids" {
  description = "Internal Load Balancer backend address pool IDs"
  type        = list(string)
  default     = []
}

variable "application_gateway_backend_address_pool_ids" {
  description = "Application Gateway backend address pool IDs"
  type        = list(string)
  default     = []
}