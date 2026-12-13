
variable "route_table_name" {
  description = "Name of the route table"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group containing the route table"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID associated with the route table"
  type        = string
}

variable "routes" {
  description = "Routes configured in the route table"

  type = list(object({
    name                = string
    address_prefix      = string
    next_hop_type       = string
    next_hop_ip_address = optional(string)
  }))
}

variable "tags" {
  description = "Tags assigned to the route table"
  type        = map(string)
}
