variable "bastion_name" {
  description = "Name of the Azure Bastion host"
  type        = string
}

variable "public_ip_name" {
  description = "Name of the Bastion public IP"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for Bastion resources"
  type        = string
}

variable "subnet_id" {
  description = "Resource ID of the existing AzureBastionSubnet"
  type        = string
}

variable "sku" {
  description = "Azure Bastion SKU"
  type        = string
}

#Get it from root main
variable "scale_units" {
  description = "Number of Bastion scale units"
  type        = number
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
}