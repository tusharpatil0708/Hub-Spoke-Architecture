output "load_balancer_id" {
  description = "Internal Load Balancer resource ID"
  value       = azurerm_lb.internal.id
}

output "load_balancer_name" {
  description = "Internal Load Balancer name"
  value       = azurerm_lb.internal.name
}

output "frontend_private_ip" {
  description = "Internal Load Balancer frontend private IP"
  value       = azurerm_lb.internal.private_ip_address
}

output "backend_address_pool_id" {
  description = "Backend address pool resource ID"
  value       = azurerm_lb_backend_address_pool.app.id
}

output "health_probe_id" {
  description = "Application health probe resource ID"
  value       = azurerm_lb_probe.app_health.id
}