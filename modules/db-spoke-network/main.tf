
resource "azurerm_virtual_network" "db_spoke_virtual_network" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  dns_servers         = var.dns_servers

  tags = var.tags
}

resource "azurerm_subnet" "db_private_endpoint_subnet" {
  name                 = var.subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.db_spoke_virtual_network.name
  address_prefixes     = [var.subnet_address_prefix]

  private_endpoint_network_policies = "Enabled"
}
