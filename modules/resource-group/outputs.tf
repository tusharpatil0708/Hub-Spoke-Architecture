output "name" {
  description = "Name of the Azure Resource Group"
  value       = azurerm_resource_group.resource_group.name
}

output "id" {
  description = "ID of the Azure Resource Group"
  value       = azurerm_resource_group.resource_group.id
}

output "location" {
  description = "Location of the Azure Resource Group"
  value       = azurerm_resource_group.resource_group.location
}