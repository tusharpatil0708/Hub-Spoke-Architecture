# ---------------------------------------------------
# Log Analytics Workspace Outputs
# ---------------------------------------------------

output "workspace_id" {
  description = "Log Analytics Workspace ID"
  value       = azurerm_log_analytics_workspace.log_analytics.workspace_id
}

output "workspace_name" {
  description = "Log Analytics Workspace name"
  value       = azurerm_log_analytics_workspace.log_analytics.name
}

output "workspace_resource_id" {
  description = "Azure Resource ID of the Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.log_analytics.id
}

output "workspace_location" {
  description = "Log Analytics Workspace location"
  value       = azurerm_log_analytics_workspace.log_analytics.location
}


output "linux_dcr_id" {
  description = "Resource ID of the Linux Data Collection Rule"
  value       = azurerm_monitor_data_collection_rule.linux_monitoring.id
}

output "linux_dcr_name" {
  description = "Name of the Linux Data Collection Rule"
  value       = azurerm_monitor_data_collection_rule.linux_monitoring.name
}
