
output "key_vault_id" {
  description = "Resource ID of Azure Key Vault"
  value       = azurerm_key_vault.key_vault.id
}

output "key_vault_name" {
  description = "Name of Azure Key Vault"
  value       = azurerm_key_vault.key_vault.name
}

output "key_vault_uri" {
  description = "URI of Azure Key Vault"
  value       = azurerm_key_vault.key_vault.vault_uri
}
