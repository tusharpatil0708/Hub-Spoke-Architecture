
variable "name" {
  description = "Name of the Network Security Group"
  type        = string
}

variable "location" {
  description = "Azure region for the Network Security Group"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group containing the Network Security Group"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID where the NSG will be associated"
  type        = string
}

variable "security_rules" {
  description = "Inbound security rules for the Network Security Group"

  type = map(object({
    priority               = number
    direction              = string
    access                 = string
    protocol               = string
    source_address_prefix  = string
    destination_port_range = string
  }))
}

variable "tags" {
  description = "Tags assigned to the Network Security Group"
  type        = map(string)
}
