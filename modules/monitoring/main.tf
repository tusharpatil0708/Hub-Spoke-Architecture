# ---------------------------------------------------
# Log Analytics Workspace
# ---------------------------------------------------

resource "azurerm_log_analytics_workspace" "log_analytics" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku               = var.sku
  retention_in_days = var.retention_in_days
  daily_quota_gb    = var.daily_quota_gb

  internet_ingestion_enabled = true
  internet_query_enabled     = true

  tags = var.tags
}

# ---------------------------------------------------
# Azure Firewall Diagnostic Settings
# ---------------------------------------------------

resource "azurerm_monitor_diagnostic_setting" "firewall" {
  name                       = "diag-hs-dev-krc-firewall"
  target_resource_id         = var.firewall_resource_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.log_analytics.id

  enabled_log {
    category = "AZFWNetworkRule"
  }

  enabled_log {
    category = "AZFWApplicationRule"
  }

  enabled_log {
    category = "AZFWNatRule"
  }

  enabled_log {
    category = "AZFWThreatIntel"
  }

  enabled_log {
    category = "AZFWDnsQuery"
  }

  enabled_log {
    category = "AZFWIdpsSignature"
  }

  enabled_log {
    category = "AZFWFqdnResolveFailure"
  }

  enabled_log {
    category = "AZFWFlowTrace"
  }

  enabled_metric {
    category = "AllMetrics"
  }

  log_analytics_destination_type = "Dedicated"
}

# ---------------------------------------------------
# Application Gateway Diagnostic Settings
# ---------------------------------------------------

resource "azurerm_monitor_diagnostic_setting" "application_gateway" {
  name                       = "diag-hs-dev-krc-appgw"
  target_resource_id         = var.application_gateway_resource_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.log_analytics.id

  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }

  enabled_log {
    category = "ApplicationGatewayPerformanceLog"
  }

  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }

  enabled_metric {
    category = "AllMetrics"
  }
  log_analytics_destination_type = "Dedicated"
}

# ---------------------------------------------------
# Azure Monitor Agent - Web VMSS
# ---------------------------------------------------

resource "azurerm_virtual_machine_scale_set_extension" "web_ama" {
  name                         = "AzureMonitorLinuxAgent"
  virtual_machine_scale_set_id = var.web_vmss_id

  publisher            = "Microsoft.Azure.Monitor"
  type                 = "AzureMonitorLinuxAgent"
  type_handler_version = "1.0"

  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
}

# ---------------------------------------------------
# Azure Monitor Agent - App VMSS
# ---------------------------------------------------

resource "azurerm_virtual_machine_scale_set_extension" "app_ama" {
  name                         = "AzureMonitorLinuxAgent"
  virtual_machine_scale_set_id = var.app_vmss_id

  publisher            = "Microsoft.Azure.Monitor"
  type                 = "AzureMonitorLinuxAgent"
  type_handler_version = "1.0"

  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
}


# ---------------------------------------------------
# Data Collection Rule - Linux Monitoring
# ---------------------------------------------------

resource "azurerm_monitor_data_collection_rule" "linux_monitoring" {
  name                = var.name_prefix
  resource_group_name = var.resource_group_name
  location            = var.location
  kind                = "Linux"

  description = "Centralized Linux monitoring for Web and App VMSS"

  destinations {
    log_analytics {
      name                  = "law-destination"
      workspace_resource_id = azurerm_log_analytics_workspace.log_analytics.id
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog"]
    destinations = ["law-destination"]
  }

  data_flow {
    streams      = ["Microsoft-Perf"]
    destinations = ["law-destination"]
  }

  data_sources {
    syslog {
      name    = "linux-syslog"
      streams = ["Microsoft-Syslog"]
      facility_names = [
        "auth",
        "authpriv",
        "daemon",
        "syslog",
        "user"
      ]
      log_levels = [
        "Warning",
        "Error",
        "Critical",
        "Alert",
        "Emergency"
      ]
    }

    performance_counter {
      name                          = "linux-performance"
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60

      counter_specifiers = [
        "\\Processor(*)\\% Processor Time",
        "\\Memory(*)\\% Used Memory",
        "\\Logical Disk(*)\\% Used Space"
      ]
    }
  }

  tags = var.tags
}

# ---------------------------------------------------
# DCR Association - Web VMSS
# ---------------------------------------------------

resource "azurerm_monitor_data_collection_rule_association" "web_vmss" {
  name                    = "dcra-hs-dev-krc-web"
  target_resource_id      = var.web_vmss_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.linux_monitoring.id
}

# ---------------------------------------------------
# DCR Association - App VMSS
# ---------------------------------------------------

resource "azurerm_monitor_data_collection_rule_association" "app_vmss" {
  name                    = "dcra-hs-dev-krc-app"
  target_resource_id      = var.app_vmss_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.linux_monitoring.id
}