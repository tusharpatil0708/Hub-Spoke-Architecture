
output "application_gateway_id" {
  description = "Application Gateway resource ID"
  value       = azurerm_application_gateway.application_gateway.id
}

output "application_gateway_name" {
  description = "Application Gateway name"
  value       = azurerm_application_gateway.application_gateway.name
}

output "public_ip_address" {
  description = "Application Gateway public IP address"
  value       = azurerm_public_ip.application_gateway.ip_address
}

output "public_ip_id" {
  description = "Application Gateway public IP resource ID"
  value       = azurerm_public_ip.application_gateway.id
}

#Check it is for only single backend pool
output "backend_address_pool_id" {
  description = "Web VMSS backend pool resource ID"
  value       = one(azurerm_application_gateway.application_gateway.backend_address_pool).id
}
