
output "network_security_group_name" {
  description = "Name of the Network Security Group"
  value       = azurerm_network_security_group.network_security_group.name
}

output "network_security_group_id" {
  description = "Resource ID of the Network Security Group"
  value       = azurerm_network_security_group.network_security_group.id
}

output "subnet_association_id" {
  description = "Resource ID of the subnet NSG association"
  value       = azurerm_subnet_network_security_group_association.subnet_association.id
}
