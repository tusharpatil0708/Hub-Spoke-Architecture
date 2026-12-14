
# ---------------------------------------------------
# Azure SQL Logical Server
# ---------------------------------------------------

resource "azurerm_mssql_server" "sql_server" {
  name                                    = var.sql_server_name
  resource_group_name                     = var.resource_group_name
  location                                = var.location
  version                                 = "12.0"
  administrator_login                     = var.sql_admin_username
  administrator_login_password_wo         = var.sql_admin_password
  administrator_login_password_wo_version = 1

  minimum_tls_version = "1.2"
  #initially it was true
  public_network_access_enabled = false
  connection_policy             = "Proxy"

  tags = var.tags
}

# ---------------------------------------------------
# Azure SQL Database - Basic Tier
# ---------------------------------------------------

resource "azurerm_mssql_database" "sql_database" {
  name      = var.sql_database_name
  server_id = azurerm_mssql_server.sql_server.id

  sku_name    = var.sql_database_sku_name
  max_size_gb = var.sql_database_max_size_gb

  tags = var.tags
}

# ---------------------------------------------------
# Private DNS Zone - Azure SQL
# ---------------------------------------------------

resource "azurerm_private_dns_zone" "sql_private_dns" {
  name                = var.private_dns_zone_name
  resource_group_name = var.resource_group_name

  tags = var.tags
}

# ---------------------------------------------------
# Private DNS - App Spoke VNet Link
# ---------------------------------------------------

resource "azurerm_private_dns_zone_virtual_network_link" "app_vnet_link" {
  name                  = "link-${var.name_prefix}-app-sql"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.sql_private_dns.name
  virtual_network_id    = var.app_vnet_id
  registration_enabled  = false

  tags = var.tags
}

# ---------------------------------------------------
# Private DNS - DB Spoke VNet Link
# ---------------------------------------------------

resource "azurerm_private_dns_zone_virtual_network_link" "db_vnet_link" {
  name                  = "link-${var.name_prefix}-db-sql"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.sql_private_dns.name
  virtual_network_id    = var.db_vnet_id
  registration_enabled  = false

  tags = var.tags
}

# ---------------------------------------------------
# Azure SQL Private Endpoint
# ---------------------------------------------------

resource "azurerm_private_endpoint" "sql_private_endpoint" {
  name                = var.private_endpoint_name
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "psc-${var.name_prefix}-sql"
    private_connection_resource_id = azurerm_mssql_server.sql_server.id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "pdzg-${var.name_prefix}-sql"
    private_dns_zone_ids = [azurerm_private_dns_zone.sql_private_dns.id]
  }

  tags = var.tags
}

# ---------------------------------------------------
# Private DNS - Hub VNet Link
# ---------------------------------------------------

resource "azurerm_private_dns_zone_virtual_network_link" "hub_vnet_link" {
  name                  = "link-${var.name_prefix}-hub-sql"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.sql_private_dns.name
  virtual_network_id    = var.hub_vnet_id
  registration_enabled  = false

  tags = var.tags
}