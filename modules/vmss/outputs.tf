
# ---------------------------------------------------
# VM Scale Set Outputs
# ---------------------------------------------------

output "vmss_id" {
  description = "Resource ID of the Virtual Machine Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.vmss.id
}

output "vmss_name" {
  description = "Name of the Virtual Machine Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.vmss.name
}

output "vmss_unique_id" {
  description = "Unique identifier of the Virtual Machine Scale Set"
  value       = azurerm_linux_virtual_machine_scale_set.vmss.unique_id
}

output "vmss_location" {
  description = "Azure region where the VMSS is deployed"
  value       = azurerm_linux_virtual_machine_scale_set.vmss.location
}

output "vmss_instances" {
  description = "Initial number of VMSS instances"
  value       = azurerm_linux_virtual_machine_scale_set.vmss.instances
}

output "vmss_identity_principal_id" {
  description = "Principal ID of the VMSS system-assigned managed identity"
  value       = azurerm_linux_virtual_machine_scale_set.vmss.identity[0].principal_id
}
