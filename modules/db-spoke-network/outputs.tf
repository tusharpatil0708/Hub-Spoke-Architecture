
output "virtual_network_name" {
  description = "Name of the DB Spoke Virtual Network"
  value       = azurerm_virtual_network.db_spoke_virtual_network.name
}

output "virtual_network_id" {
  description = "Resource ID of the DB Spoke Virtual Network"
  value       = azurerm_virtual_network.db_spoke_virtual_network.id
}

output "address_space" {
  description = "Address space of the DB Spoke Virtual Network"
  value       = azurerm_virtual_network.db_spoke_virtual_network.address_space
}

output "private_endpoint_subnet_name" {
  description = "Name of the Private Endpoint subnet"
  value       = azurerm_subnet.db_private_endpoint_subnet.name
}

output "private_endpoint_subnet_id" {
  description = "Resource ID of the Private Endpoint subnet"
  value       = azurerm_subnet.db_private_endpoint_subnet.id
}

output "private_endpoint_subnet_address_prefix" {
  description = "Address prefix of the Private Endpoint subnet"
  value       = azurerm_subnet.db_private_endpoint_subnet.address_prefixes
}
