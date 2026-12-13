
variable "name" {
  description = "Name of the autoscale setting"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the autoscale setting"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "target_resource_id" {
  description = "Target VMSS resource ID"
  type        = string
}

variable "default_capacity" {
  type = number
}

variable "minimum_capacity" {
  type = number
}

variable "maximum_capacity" {
  type = number
}

variable "scale_out_cpu_threshold" {
  type = number
}

variable "scale_in_cpu_threshold" {
  type = number
}

variable "scale_out_time_window" {
  type = string
}

variable "scale_in_time_window" {
  type = string
}

variable "profile_name" {
  description = "Name of the autoscale profile"
  type        = string
}

variable "tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}
