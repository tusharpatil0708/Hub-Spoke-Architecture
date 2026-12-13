# ---------------------------------------------------
# Internal Load Balancer
# ---------------------------------------------------

resource "azurerm_lb" "internal" {
  name                = var.load_balancer_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                          = "frontend-app"
    subnet_id                     = var.subnet_id
    private_ip_address            = var.frontend_private_ip
    private_ip_address_allocation = "Static"
  }

  tags = var.tags
}

# ---------------------------------------------------
# Backend Address Pool
# ---------------------------------------------------

resource "azurerm_lb_backend_address_pool" "app" {
  name            = var.backend_pool_name
  loadbalancer_id = azurerm_lb.internal.id
}

# ---------------------------------------------------
# Application Health Probe
# ---------------------------------------------------

resource "azurerm_lb_probe" "app_health" {
  name                = var.health_probe_name
  loadbalancer_id     = azurerm_lb.internal.id
  protocol            = "Http"
  port                = 5000
  request_path        = "/health"
  interval_in_seconds = 5
  number_of_probes    = 2
}

# ---------------------------------------------------
# Application Load Balancing Rule
# ---------------------------------------------------

resource "azurerm_lb_rule" "app" {
  name                           = var.ilb_rule_name
  loadbalancer_id                = azurerm_lb.internal.id
  protocol                       = "Tcp"
  frontend_port                  = 5000
  backend_port                   = 5000
  frontend_ip_configuration_name = "frontend-app"

  backend_address_pool_ids = [
    azurerm_lb_backend_address_pool.app.id
  ]

  probe_id = azurerm_lb_probe.app_health.id

  load_distribution       = "Default"
  idle_timeout_in_minutes = 4
  floating_ip_enabled     = false
}