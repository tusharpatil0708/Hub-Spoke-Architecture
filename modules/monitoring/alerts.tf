
# ---------------------------------------------------
# Azure Monitor - Action Group
# ---------------------------------------------------

resource "azurerm_monitor_action_group" "monitoring_alerts" {
  name                = "ag-hs-dev-krc-monitor"
  resource_group_name = var.resource_group_name
  short_name          = "hsdevalerts"
  enabled             = true

  email_receiver {
    name                    = "primary-email"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }

  tags = var.tags
}

# ---------------------------------------------------
# CPU Alert - Web VMSS
# ---------------------------------------------------

resource "azurerm_monitor_metric_alert" "web_vmss_cpu" {
  name                = "alert-hs-dev-krc-web-cpu"
  resource_group_name = var.resource_group_name
  scopes              = [var.web_vmss_id]

  description   = "Web VMSS average CPU utilization exceeds 80%."
  severity      = 2
  frequency     = "PT1M"
  window_size   = "PT5M"
  auto_mitigate = true

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.monitoring_alerts.id
  }

  tags = var.tags
}

# ---------------------------------------------------
# CPU Alert - App VMSS
# ---------------------------------------------------

resource "azurerm_monitor_metric_alert" "app_vmss_cpu" {
  name                = "alert-hs-dev-krc-app-cpu"
  resource_group_name = var.resource_group_name
  scopes              = [var.app_vmss_id]

  description   = "App VMSS average CPU utilization exceeds 80%."
  severity      = 2
  frequency     = "PT1M"
  window_size   = "PT5M"
  auto_mitigate = true

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.monitoring_alerts.id
  }

  tags = var.tags
}

# ---------------------------------------------------
# Missing Heartbeat Alert - Web VMSS
# ---------------------------------------------------

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "web_heartbeat" {
  name                = "alert-hs-dev-krc-web-heartbeat"
  resource_group_name = var.resource_group_name
  location            = var.location

  display_name = "Web VMSS - Missing Heartbeat"
  description  = "No Web VMSS heartbeat has been received in the last 10 minutes."
  scopes       = [azurerm_log_analytics_workspace.log_analytics.id]

  enabled                 = true
  severity                = 2
  evaluation_frequency    = "PT5M"
  window_duration         = "PT10M"
  auto_mitigation_enabled = true

  criteria {
    query = <<-QUERY
    Heartbeat
    | where TimeGenerated > ago(10m)
    | where Computer startswith "vmss-hs-dev-krc-web"
    | summarize HeartbeatCount = count()
  QUERY

    metric_measure_column   = "HeartbeatCount"
    time_aggregation_method = "Maximum"
    operator                = "LessThan"
    threshold               = 1
  }

  action {
    action_groups = [azurerm_monitor_action_group.monitoring_alerts.id]
  }

  tags = var.tags
}

# ---------------------------------------------------
# Missing Heartbeat Alert - App VMSS
# ---------------------------------------------------

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "app_heartbeat" {
  name                = "alert-hs-dev-krc-app-heartbeat"
  resource_group_name = var.resource_group_name
  location            = var.location

  display_name = "App VMSS - Missing Heartbeat"
  description  = "No App VMSS heartbeat has been received in the last 10 minutes."
  scopes       = [azurerm_log_analytics_workspace.log_analytics.id]

  enabled                 = true
  severity                = 2
  evaluation_frequency    = "PT5M"
  window_duration         = "PT10M"
  auto_mitigation_enabled = true

  criteria {
    query = <<-QUERY
    Heartbeat
    | where TimeGenerated > ago(10m)
    | where Computer startswith "vmss-hs-dev-krc-app"
    | summarize HeartbeatCount = count()
  QUERY

    metric_measure_column   = "HeartbeatCount"
    time_aggregation_method = "Maximum"
    operator                = "LessThan"
    threshold               = 1
  }

  action {
    action_groups = [azurerm_monitor_action_group.monitoring_alerts.id]
  }

  tags = var.tags
}

# ---------------------------------------------------
# Application Gateway - Unhealthy Backend Alert
# ---------------------------------------------------

resource "azurerm_monitor_metric_alert" "app_gateway_unhealthy_backend" {
  name                = "alert-hs-dev-krc-appgw-unhealthy"
  resource_group_name = var.resource_group_name
  scopes              = [var.application_gateway_resource_id]

  description   = "Application Gateway has one or more unhealthy backend hosts."
  severity      = 1
  frequency     = "PT1M"
  window_size   = "PT5M"
  auto_mitigate = true

  criteria {
    metric_namespace = "Microsoft.Network/applicationGateways"
    metric_name      = "UnhealthyHostCount"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 0
  }

  action {
    action_group_id = azurerm_monitor_action_group.monitoring_alerts.id
  }

  tags = var.tags
}
