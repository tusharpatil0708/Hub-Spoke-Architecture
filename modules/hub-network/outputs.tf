
output "virtual_network_name" {
  description = "Name of the Hub Virtual Network"
  value       = azurerm_virtual_network.hub_virtual_network.name
}

output "virtual_network_id" {
  description = "Resource ID of the Hub Virtual Network"
  value       = azurerm_virtual_network.hub_virtual_network.id
}

output "address_space" {
  description = "Address space of the Hub Virtual Network"
  value       = azurerm_virtual_network.hub_virtual_network.address_space
}

output "subnet_ids" {
  description = "Map of Hub subnet names and their resource IDs"
  value = {
    for subnet_name, subnet in azurerm_subnet.hub_subnets :
    subnet_name => subnet.id
  }
}
