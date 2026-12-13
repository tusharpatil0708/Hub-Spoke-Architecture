
output "virtual_network_name" {
  description = "Name of the App Spoke Virtual Network"
  value       = azurerm_virtual_network.app_spoke_virtual_network.name
}

output "virtual_network_id" {
  description = "Resource ID of the App Spoke Virtual Network"
  value       = azurerm_virtual_network.app_spoke_virtual_network.id
}

output "address_space" {
  description = "Address space of the App Spoke Virtual Network"
  value       = azurerm_virtual_network.app_spoke_virtual_network.address_space
}

output "subnet_ids" {
  description = "Map of App Spoke subnet names and resource IDs"
  value = {
    for subnet_name, subnet in azurerm_subnet.app_spoke_subnets :
    subnet_name => subnet.id
  }
}

output "subnet_address_prefixes" {
  description = "Map of App Spoke subnet names and address prefixes"
  value = {
    for subnet_name, subnet in azurerm_subnet.app_spoke_subnets :
    subnet_name => subnet.address_prefixes
  }
}
