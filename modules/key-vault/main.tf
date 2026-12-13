
resource "azurerm_key_vault" "key_vault" {
  name                = var.key_vault_name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id

  sku_name = "standard"

  rbac_authorization_enabled = true

  soft_delete_retention_days = 7
  purge_protection_enabled   = true

  public_network_access_enabled = true

  network_acls {
    bypass         = "None"
    default_action = "Deny"

    ip_rules = var.allowed_ip_addresses

    virtual_network_subnet_ids = []
  }

  tags = var.tags
}
