
output "route_table_id" {
  description = "Resource ID of the route table"
  value       = azurerm_route_table.route_table.id
}

output "route_table_name" {
  description = "Name of the route table"
  value       = azurerm_route_table.route_table.name
}

output "subnet_association_id" {
  description = "ID of the subnet route table association"
  value       = azurerm_subnet_route_table_association.subnet_association.id
}
