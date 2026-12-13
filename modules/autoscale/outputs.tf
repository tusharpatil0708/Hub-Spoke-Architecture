
output "autoscale_setting_id" {
  description = "ID of the Azure Monitor autoscale setting"
  value       = azurerm_monitor_autoscale_setting.autoscale_setting.id
}

output "autoscale_setting_name" {
  description = "Name of the Azure Monitor autoscale setting"
  value       = azurerm_monitor_autoscale_setting.autoscale_setting.name
}
