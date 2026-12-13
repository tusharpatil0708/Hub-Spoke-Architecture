
output "sql_server_name" {
  description = "Name of the Azure SQL logical server"
  value       = azurerm_mssql_server.sql_server.name
}

output "sql_server_fully_qualified_domain_name" {
  description = "Fully qualified domain name of the SQL server"
  value       = azurerm_mssql_server.sql_server.fully_qualified_domain_name
}

output "sql_database_name" {
  description = "Name of the Azure SQL database"
  value       = azurerm_mssql_database.sql_database.name
}

output "private_endpoint_id" {
  description = "Resource ID of the SQL Private Endpoint"
  value       = azurerm_private_endpoint.sql_private_endpoint.id
}

output "private_dns_zone_id" {
  description = "Resource ID of the SQL Private DNS Zone"
  value       = azurerm_private_dns_zone.sql_private_dns.id
}

output "private_endpoint_ip" {
  description = "Private IP address of the SQL Private Endpoint"
  value       = azurerm_private_endpoint.sql_private_endpoint.private_service_connection[0].private_ip_address
}
