variable "load_balancer_name" {
  description = "Name of the Internal Load Balancer"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the Load Balancer"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for the ILB frontend"
  type        = string
}

variable "frontend_private_ip" {
  description = "Static private IP address for the ILB frontend"
  type        = string
}

variable "backend_pool_name" {
  description = "Name of the Internal Load Balancer backend pool"
  type        = string
}

variable "health_probe_name" {
  description = "Name of the Internal Load Balancer health probe"
  type        = string
}

variable "ilb_rule_name" {
  description = "Name of the Internal Load Balancer rule"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
}