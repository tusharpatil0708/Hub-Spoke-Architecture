
variable "name" {
  description = "Name of the DB Spoke Virtual Network"
  type        = string
}

variable "location" {
  description = "Azure region for the DB Spoke Virtual Network"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the DB Spoke Resource Group"
  type        = string
}

variable "address_space" {
  description = "Address space assigned to the DB Spoke Virtual Network"
  type        = list(string)
}

variable "subnet_name" {
  description = "Name of the Private Endpoint subnet"
  type        = string
}

variable "subnet_address_prefix" {
  description = "CIDR address prefix assigned to the Private Endpoint subnet"
  type        = string
}

variable "tags" {
  description = "Tags assigned to the DB Spoke Virtual Network"
  type        = map(string)
}
variable "dns_servers" {
  description = "DNS servers for the DB spoke virtual network"
  type        = list(string)
  default     = []
}