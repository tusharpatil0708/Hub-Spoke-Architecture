
variable "name" {
  description = "Name of the Hub Virtual Network"
  type        = string
}

variable "location" {
  description = "Azure region for the Hub Virtual Network"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Hub Resource Group"
  type        = string
}

variable "address_space" {
  description = "Address space assigned to the Hub Virtual Network"
  type        = list(string)
}

variable "subnets" {
  description = "Map of Hub subnet names and their CIDR address prefixes"
  type        = map(string)
}

variable "tags" {
  description = "Tags assigned to the Hub Virtual Network"
  type        = map(string)
}
