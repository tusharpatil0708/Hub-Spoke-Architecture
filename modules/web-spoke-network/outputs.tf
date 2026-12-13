
output "virtual_network_name" {
  description = "Name of the Web Spoke Virtual Network"
  value       = azurerm_virtual_network.web_spoke_virtual_network.name
}

output "virtual_network_id" {
  description = "Resource ID of the Web Spoke Virtual Network"
  value       = azurerm_virtual_network.web_spoke_virtual_network.id
}

output "address_space" {
  description = "Address space of the Web Spoke Virtual Network"
  value       = azurerm_virtual_network.web_spoke_virtual_network.address_space
}

output "web_subnet_name" {
  description = "Name of the Web subnet"
  value       = azurerm_subnet.web_spoke_subnet.name
}

output "web_subnet_id" {
  description = "Resource ID of the Web subnet"
  value       = azurerm_subnet.web_spoke_subnet.id
}

output "web_subnet_address_prefix" {
  description = "Address prefix of the Web subnet"
  value       = azurerm_subnet.web_spoke_subnet.address_prefixes
}
