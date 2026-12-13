
output "firewall_id" {
  description = "Resource ID of Azure Firewall"
  value       = azurerm_firewall.hub_firewall.id
}

output "firewall_private_ip" {
  description = "Private IP address of Azure Firewall"
  value       = azurerm_firewall.hub_firewall.ip_configuration[0].private_ip_address
}

output "firewall_public_ip" {
  description = "Public IP address of Azure Firewall"
  value       = azurerm_public_ip.firewall_public_ip.ip_address
}

output "firewall_policy_id" {
  description = "Resource ID of the Azure Firewall Policy"
  value       = azurerm_firewall_policy.hub_firewall_policy.id
}

output "firewall_policy_name" {
  description = "Name of the Azure Firewall Policy"
  value       = azurerm_firewall_policy.hub_firewall_policy.name
}

output "outbound_rule_collection_group_id" {
  description = "Resource ID of the outbound Firewall Policy Rule Collection Group"
  value       = azurerm_firewall_policy_rule_collection_group.outbound_application.id
}
