
# ---------------------------------------------------
# Application Gateway - Public IP
# ---------------------------------------------------

resource "azurerm_public_ip" "application_gateway" {
  name                = var.public_ip_name
  resource_group_name = var.resource_group_name
  location            = var.location

  allocation_method = "Static"
  sku               = "Standard"

  tags = var.tags
}


# ---------------------------------------------------
# Web Application Firewall Policy
# ---------------------------------------------------

resource "azurerm_web_application_firewall_policy" "hub" {
  name                = var.waf_policy_name
  resource_group_name = var.resource_group_name
  location            = var.location

  policy_settings {
    enabled = true
    mode    = "Prevention"

    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
    request_body_check          = true
  }

  managed_rules {
    #Excludes the Host header value from inspection by rule 920350 only. This is a targeted security exception, not a complete bypass of WAF
    exclusion {
      match_variable          = "RequestHeaderValues"
      selector                = "Host"
      selector_match_operator = "Equals"

      excluded_rule_set {
        type    = "OWASP"
        version = "3.2"

        rule_group {
          rule_group_name = "REQUEST-920-PROTOCOL-ENFORCEMENT"
          excluded_rules  = ["920350"]
        }
      }
    }
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }

  tags = var.tags
}


# ---------------------------------------------------
# Application Gateway - WAF_v2
# ---------------------------------------------------

resource "azurerm_application_gateway" "application_gateway" {
  name                = var.application_gateway_name
  resource_group_name = var.resource_group_name
  location            = var.location
  firewall_policy_id  = azurerm_web_application_firewall_policy.hub.id

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = var.min_capacity
    max_capacity = var.max_capacity
  }

  # ---------------------------------------------------
  # Gateway Subnet
  # ---------------------------------------------------

  gateway_ip_configuration {
    name      = "gateway-ip-configuration"
    subnet_id = var.subnet_id
  }

  # ---------------------------------------------------
  # Frontend Configuration
  # ---------------------------------------------------

  frontend_ip_configuration {
    name                 = "frontend-public"
    public_ip_address_id = azurerm_public_ip.application_gateway.id
  }

  frontend_port {
    name = "frontend-port-80"
    port = 80
  }

  # ---------------------------------------------------
  # Backend Pool - Web VMSS
  # ---------------------------------------------------

  backend_address_pool {
    name         = var.backend_address_pool_name
    ip_addresses = var.backend_address_pool_ip_addresses
  }

  # ---------------------------------------------------
  # Backend HTTP Settings
  # ---------------------------------------------------

  backend_http_settings {
    name                  = "web-backend-http"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
    probe_name            = "web-health-probe"
  }

  # ---------------------------------------------------
  # Web Backend Health Probe
  # ---------------------------------------------------

  probe {
    name                = "web-health-probe"
    protocol            = "Http"
    host                = var.health_probe_host
    path                = var.health_probe_path
    interval            = 30
    timeout             = 30
    unhealthy_threshold = 3

    match {
      status_code = ["200-399"]
    }
  }

  # ---------------------------------------------------
  # HTTP Listener
  # ---------------------------------------------------

  http_listener {
    name                           = "web-http-listener"
    frontend_ip_configuration_name = "frontend-public"
    frontend_port_name             = "frontend-port-80"
    protocol                       = "Http"
  }

  # ---------------------------------------------------
  # Request Routing Rule
  # ---------------------------------------------------

  request_routing_rule {
    name                       = "web-routing-rule"
    rule_type                  = "Basic"
    http_listener_name         = "web-http-listener"
    backend_address_pool_name  = var.backend_address_pool_name
    backend_http_settings_name = "web-backend-http"
    priority                   = 100
  }

  tags = var.tags
}
