output "bastion_id" {
  description = "Resource ID of Azure Bastion"
  value       = azurerm_bastion_host.bastion.id
}

output "bastion_name" {
  description = "Name of Azure Bastion"
  value       = azurerm_bastion_host.bastion.name
}

output "bastion_public_ip" {
  description = "Public IP address of Azure Bastion"
  value       = azurerm_public_ip.bastion.ip_address
}

output "bastion_public_ip_id" {
  description = "Resource ID of Bastion public IP"
  value       = azurerm_public_ip.bastion.id
}