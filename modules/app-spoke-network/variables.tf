
variable "name" {
  description = "Name of the App Spoke Virtual Network"
  type        = string
}

variable "location" {
  description = "Azure region for the App Spoke Virtual Network"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the App Spoke Resource Group"
  type        = string
}

variable "address_space" {
  description = "Address space assigned to the App Spoke Virtual Network"
  type        = list(string)
}

variable "subnets" {
  description = "Map of App Spoke subnet names and CIDR address prefixes"
  type        = map(string)
}

variable "tags" {
  description = "Tags assigned to the App Spoke Virtual Network"
  type        = map(string)
}

variable "dns_servers" {
  description = "DNS servers for the App spoke virtual network"
  type        = list(string)
  default     = []
}