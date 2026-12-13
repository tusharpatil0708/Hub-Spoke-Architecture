
variable "name" {
  description = "Name of the Web Spoke Virtual Network"
  type        = string
}

variable "location" {
  description = "Azure region for the Web Spoke Virtual Network"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Web Spoke Resource Group"
  type        = string
}

variable "address_space" {
  description = "Address space assigned to the Web Spoke Virtual Network"
  type        = list(string)
}

variable "subnet_name" {
  description = "Name of the Web subnet"
  type        = string
}

variable "subnet_address_prefix" {
  description = "CIDR address prefix assigned to the Web subnet"
  type        = string
}

variable "tags" {
  description = "Tags assigned to the Web Spoke Virtual Network"
  type        = map(string)
}
variable "dns_servers" {
  description = "DNS servers for the Web spoke virtual network"
  type        = list(string)
  default     = []
}