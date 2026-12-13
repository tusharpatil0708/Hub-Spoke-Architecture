
variable "hub_to_spoke_peering_name" {
  description = "Name of the peering from Hub to Spoke"
  type        = string
}

variable "spoke_to_hub_peering_name" {
  description = "Name of the peering from Spoke to Hub"
  type        = string
}

variable "hub_resource_group_name" {
  description = "Resource Group containing the Hub VNet"
  type        = string
}

variable "spoke_resource_group_name" {
  description = "Resource Group containing the Spoke VNet"
  type        = string
}

variable "hub_virtual_network_name" {
  description = "Name of the Hub Virtual Network"
  type        = string
}

variable "spoke_virtual_network_name" {
  description = "Name of the Spoke Virtual Network"
  type        = string
}

variable "hub_virtual_network_id" {
  description = "Resource ID of the Hub Virtual Network"
  type        = string
}

variable "spoke_virtual_network_id" {
  description = "Resource ID of the Spoke Virtual Network"
  type        = string
}

variable "allow_virtual_network_access" {
  description = "Allow private network traffic between the peered VNets"
  type        = bool
  default     = true
}

variable "allow_forwarded_traffic" {
  description = "Allow traffic forwarded from the remote VNet"
  type        = bool
  default     = true
}
