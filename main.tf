data "azurerm_client_config" "current" {}

# ---------------------------------------------------
# Hub Resource Group
# ---------------------------------------------------

module "hub_resource_group" {
  source = "./modules/resource-group"

  name     = "rg-${local.naming_prefix}-hub"
  location = var.location

  tags = merge(
    local.common_tags,
    {
      Tier         = "Network"
      ResourceType = "ResourceGroup"
    }
  )
}

# ---------------------------------------------------
# Web Resource Group
# ---------------------------------------------------

module "web_resource_group" {
  source = "./modules/resource-group"

  name     = "rg-${local.naming_prefix}-web"
  location = var.location

  tags = merge(
    local.common_tags,
    {
      Tier         = "Web"
      ResourceType = "ResourceGroup"
    }
  )
}

# ---------------------------------------------------
# App Resource Group
# ---------------------------------------------------

module "app_resource_group" {
  source = "./modules/resource-group"

  name     = "rg-${local.naming_prefix}-app"
  location = var.location

  tags = merge(
    local.common_tags,
    {
      Tier         = "Application"
      ResourceType = "ResourceGroup"
    }
  )
}

# ---------------------------------------------------
# Database Resource Group
# ---------------------------------------------------

module "db_resource_group" {
  source = "./modules/resource-group"

  name     = "rg-${local.naming_prefix}-db"
  location = var.location

  tags = merge(
    local.common_tags,
    {
      Tier         = "Database"
      ResourceType = "ResourceGroup"
    }
  )
}

# ---------------------------------------------------
# Monitoring Resource Group
# ---------------------------------------------------

module "monitor_resource_group" {
  source = "./modules/resource-group"

  name     = "rg-${local.naming_prefix}-monitor"
  location = var.location

  tags = merge(
    local.common_tags,
    {
      Tier         = "Operations"
      ResourceType = "ResourceGroup"
    }
  )
}

# ---------------------------------------------------
# Security Resource Group
# ---------------------------------------------------

module "security_resource_group" {
  source = "./modules/resource-group"

  name     = "rg-${local.naming_prefix}-security"
  location = var.location

  tags = merge(
    local.common_tags,
    {
      Tier         = "Security"
      ResourceType = "ResourceGroup"
    }
  )
}

# ---------------------------------------------------
# Azure Key Vault
# ---------------------------------------------------

module "key_vault" {
  source = "./modules/key-vault"

  key_vault_name      = "kv-${local.naming_prefix}-security"
  location            = var.location
  resource_group_name = module.security_resource_group.name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  allowed_ip_addresses = concat(
    var.key_vault_allowed_ip_addresses,
    ["${module.hub_firewall.firewall_public_ip}/32"]
  )

  tags = merge(local.common_tags, {
    Tier         = "Security"
    ResourceType = "KeyVault"
  })
}

# ---------------------------------------------------
# Hub Network
# ---------------------------------------------------

module "hub_network" {
  source = "./modules/hub-network"

  name                = "vnet-${local.naming_prefix}-hub"
  location            = var.location
  resource_group_name = module.hub_resource_group.name

  address_space = var.hub_vnet_address_space
  subnets       = var.hub_subnets

  tags = merge(local.common_tags, {
    Tier         = "Network"
    ResourceType = "VirtualNetwork"
  })
}

# ---------------------------------------------------
# Web Spoke Network
# ---------------------------------------------------

module "web_spoke_network" {
  source = "./modules/web-spoke-network"

  name                = "vnet-${local.naming_prefix}-web"
  location            = var.location
  resource_group_name = module.web_resource_group.name

  address_space         = var.web_vnet_address_space
  subnet_name           = var.web_subnet_name
  subnet_address_prefix = var.web_subnet_address_prefix
  #dns_servers           = [module.hub_firewall.firewall_private_ip]

  tags = merge(local.common_tags, {
    Tier         = "Web"
    ResourceType = "VirtualNetwork"
  })
}

# ---------------------------------------------------
# App Spoke Network
# ---------------------------------------------------

module "app_spoke_network" {
  source = "./modules/app-spoke-network"

  name                = "vnet-${local.naming_prefix}-app"
  location            = var.location
  resource_group_name = module.app_resource_group.name
  #dns_servers         = [module.hub_firewall.firewall_private_ip]

  address_space = var.app_vnet_address_space
  subnets       = var.app_subnets

  tags = merge(local.common_tags, {
    Tier         = "Application"
    ResourceType = "VirtualNetwork"
  })
}

# ---------------------------------------------------
# DB Spoke Network
# ---------------------------------------------------

module "db_spoke_network" {
  source = "./modules/db-spoke-network"

  name                = "vnet-${local.naming_prefix}-db"
  location            = var.location
  resource_group_name = module.db_resource_group.name
  #dns_servers         = [module.hub_firewall.firewall_private_ip]

  address_space         = var.db_vnet_address_space
  subnet_name           = var.db_subnet_name
  subnet_address_prefix = var.db_subnet_address_prefix

  tags = merge(local.common_tags, {
    Tier         = "Database"
    ResourceType = "VirtualNetwork"
  })
}

# ---------------------------------------------------
# Hub to Web Spoke and Web Spoke to Hub VNet Peering
# ---------------------------------------------------

module "hub_web_peering" {
  source = "./modules/vnet-peering"

  hub_to_spoke_peering_name = "peer-${local.naming_prefix}-hub-to-web"
  spoke_to_hub_peering_name = "peer-${local.naming_prefix}-web-to-hub"

  hub_resource_group_name   = module.hub_resource_group.name
  spoke_resource_group_name = module.web_resource_group.name

  hub_virtual_network_name   = module.hub_network.virtual_network_name
  spoke_virtual_network_name = module.web_spoke_network.virtual_network_name

  hub_virtual_network_id   = module.hub_network.virtual_network_id
  spoke_virtual_network_id = module.web_spoke_network.virtual_network_id

  allow_virtual_network_access = var.allow_virtual_network_access
  allow_forwarded_traffic      = var.allow_forwarded_traffic
}

# ---------------------------------------------------
# Hub to App Spoke and App Spoke to Hub VNet Peering
# ---------------------------------------------------

module "hub_app_peering" {
  source = "./modules/vnet-peering"

  hub_to_spoke_peering_name = "peer-${local.naming_prefix}-hub-to-app"
  spoke_to_hub_peering_name = "peer-${local.naming_prefix}-app-to-hub"

  hub_resource_group_name   = module.hub_resource_group.name
  spoke_resource_group_name = module.app_resource_group.name

  hub_virtual_network_name   = module.hub_network.virtual_network_name
  spoke_virtual_network_name = module.app_spoke_network.virtual_network_name

  hub_virtual_network_id   = module.hub_network.virtual_network_id
  spoke_virtual_network_id = module.app_spoke_network.virtual_network_id

  allow_virtual_network_access = var.allow_virtual_network_access
  allow_forwarded_traffic      = var.allow_forwarded_traffic
}

# ---------------------------------------------------
# Hub to DB Spoke and DB Spoke to Hub VNet Peering
# ---------------------------------------------------

module "hub_db_peering" {
  source = "./modules/vnet-peering"

  hub_to_spoke_peering_name = "peer-${local.naming_prefix}-hub-to-db"
  spoke_to_hub_peering_name = "peer-${local.naming_prefix}-db-to-hub"

  hub_resource_group_name   = module.hub_resource_group.name
  spoke_resource_group_name = module.db_resource_group.name

  hub_virtual_network_name   = module.hub_network.virtual_network_name
  spoke_virtual_network_name = module.db_spoke_network.virtual_network_name

  hub_virtual_network_id   = module.hub_network.virtual_network_id
  spoke_virtual_network_id = module.db_spoke_network.virtual_network_id

  allow_virtual_network_access = var.allow_virtual_network_access
  allow_forwarded_traffic      = var.allow_forwarded_traffic
}

# ---------------------------------------------------
# Web NSG Rules
# ---------------------------------------------------

module "web_nsg" {
  source = "./modules/nsg"

  name                = "nsg-${local.naming_prefix}-web"
  location            = var.location
  resource_group_name = module.web_resource_group.name
  subnet_id           = module.web_spoke_network.web_subnet_id

  security_rules = var.web_nsg_rules

  tags = merge(local.common_tags, {
    Tier         = "Web"
    ResourceType = "NetworkSecurityGroup"
  })
}

# ---------------------------------------------------
# APP NSG Rules
# ---------------------------------------------------

module "app_nsg" {
  source = "./modules/nsg"

  name                = "nsg-${local.naming_prefix}-app"
  location            = var.location
  resource_group_name = module.app_resource_group.name
  subnet_id           = module.app_spoke_network.subnet_ids["AppSubnet"]

  security_rules = var.app_nsg_rules

  tags = merge(local.common_tags, {
    Tier         = "Application"
    ResourceType = "NetworkSecurityGroup"
  })
}

# ---------------------------------------------------
# DB NSG Rules
# ---------------------------------------------------

module "db_nsg" {
  source = "./modules/nsg"

  name                = "nsg-${local.naming_prefix}-db"
  location            = var.location
  resource_group_name = module.db_resource_group.name
  subnet_id           = module.db_spoke_network.private_endpoint_subnet_id

  security_rules = var.db_nsg_rules

  tags = merge(local.common_tags, {
    Tier         = "Database"
    ResourceType = "NetworkSecurityGroup"
  })
}

# ---------------------------------------------------
# Hub Firewall
# ---------------------------------------------------

module "hub_firewall" {
  source = "./modules/firewall"

  firewall_name        = "afw-${local.naming_prefix}-hub"
  firewall_policy_name = "afwp-${local.naming_prefix}-hub"
  public_ip_name       = "pip-${local.naming_prefix}-firewall"

  location            = var.location
  resource_group_name = module.hub_resource_group.name

  firewall_subnet_id              = module.hub_network.subnet_ids["AzureFirewallSubnet"]
  outbound_source_addresses       = var.outbound_source_addresses
  web_subnet_address_prefix       = var.web_subnet_address_prefix
  app_subnet_address_prefix       = var.app_subnets["AppSubnet"]
  sql_private_endpoint_ip         = module.sql_database.private_endpoint_ip
  ilb_frontend_private_ip         = module.internal_load_balancer.frontend_private_ip
  azure_monitor_destination_fqdns = var.azure_monitor_destination_fqdns
  key_vault_destination_fqdns     = var.key_vault_destination_fqdns

  tags = merge(local.common_tags, {
    Tier         = "Network"
    ResourceType = "AzureFirewall"
  })
}


# ---------------------------------------------------
# Web Spoke - Route Table
# ---------------------------------------------------

module "web_route_table" {
  source = "./modules/route-tables"

  route_table_name    = "rt-${local.naming_prefix}-web"
  location            = var.location
  resource_group_name = module.web_resource_group.name
  subnet_id           = module.web_spoke_network.web_subnet_id

  routes = [
    {
      name                = "default-to-hub-firewall"
      address_prefix      = var.default_route_address_prefix
      next_hop_type       = "VirtualAppliance"
      next_hop_ip_address = module.hub_firewall.firewall_private_ip
    },
    {
      name                = "app-spoke-to-hub-firewall"
      address_prefix      = var.app_vnet_address_space[0]
      next_hop_type       = "VirtualAppliance"
      next_hop_ip_address = module.hub_firewall.firewall_private_ip
    }
  ]

  tags = merge(local.common_tags, {
    Tier         = "Web"
    ResourceType = "RouteTable"
  })
}

# ---------------------------------------------------
# App Spoke - Route Table
# ---------------------------------------------------

module "app_route_table" {
  source = "./modules/route-tables"

  route_table_name    = "rt-${local.naming_prefix}-app"
  location            = var.location
  resource_group_name = module.app_resource_group.name
  subnet_id           = module.app_spoke_network.subnet_ids["AppSubnet"]

  routes = [
    {
      name                = "default-to-hub-firewall"
      address_prefix      = var.default_route_address_prefix
      next_hop_type       = "VirtualAppliance"
      next_hop_ip_address = module.hub_firewall.firewall_private_ip
    },
    {
      name                = "web-spoke-to-hub-firewall"
      address_prefix      = var.web_vnet_address_space[0]
      next_hop_type       = "VirtualAppliance"
      next_hop_ip_address = module.hub_firewall.firewall_private_ip
    },
    {
      name                = "db-spoke-to-hub-firewall"
      address_prefix      = var.db_subnet_address_prefix
      next_hop_type       = "VirtualAppliance"
      next_hop_ip_address = module.hub_firewall.firewall_private_ip
    }
  ]

  tags = merge(local.common_tags, {
    Tier         = "Application"
    ResourceType = "RouteTable"
  })
}


# ---------------------------------------------------
# DB Spoke - Route Table
# ---------------------------------------------------

module "db_route_table" {
  source = "./modules/route-tables"

  route_table_name    = "rt-${local.naming_prefix}-db"
  location            = var.location
  resource_group_name = module.db_resource_group.name
  subnet_id           = module.db_spoke_network.private_endpoint_subnet_id

  routes = [
    {
      name                = "app-spoke-to-hub-firewall"
      address_prefix      = var.app_vnet_address_space[0]
      next_hop_type       = "VirtualAppliance"
      next_hop_ip_address = module.hub_firewall.firewall_private_ip
    }
  ]

  tags = merge(local.common_tags, {
    Tier         = "Database"
    ResourceType = "RouteTable"
  })
}

# ---------------------------------------------------
# Azure SQL Database and Private Connectivity
# ---------------------------------------------------

module "sql_database" {
  source = "./modules/sql-database"

  name_prefix = local.naming_prefix

  sql_server_name   = "sql-${local.naming_prefix}-db-2341"
  sql_database_name = "sqldb-${local.naming_prefix}-app"

  location            = var.location
  resource_group_name = module.db_resource_group.name

  sql_admin_username = var.sql_admin_username
  sql_admin_password = var.sql_admin_password

  sql_database_sku_name    = var.sql_database_sku_name
  sql_database_max_size_gb = var.sql_database_max_size_gb

  private_endpoint_name      = "pe-${local.naming_prefix}-sql"
  private_endpoint_subnet_id = module.db_spoke_network.private_endpoint_subnet_id

  hub_vnet_id = module.hub_network.virtual_network_id
  app_vnet_id = module.app_spoke_network.virtual_network_id
  db_vnet_id  = module.db_spoke_network.virtual_network_id

  private_dns_zone_name = "privatelink.database.windows.net"

  tags = merge(local.common_tags, {
    Tier         = "Database"
    ResourceType = "AzureSQL"
  })
}

# ---------------------------------------------------
# Internal Load Balancer - App Tier
# ---------------------------------------------------

module "internal_load_balancer" {
  source = "./modules/internal-load-balancer"

  load_balancer_name = "ilb-${local.naming_prefix}-app"
  backend_pool_name  = "bepool-${local.naming_prefix}-app"
  health_probe_name  = "probe-${local.naming_prefix}-app"
  ilb_rule_name      = "rule-${local.naming_prefix}-app-5000"

  location            = var.location
  resource_group_name = module.app_resource_group.name

  subnet_id = module.app_spoke_network.subnet_ids["InternalLoadBalancerSubnet"]

  frontend_private_ip = cidrhost(var.app_subnets["InternalLoadBalancerSubnet"], 4)

  tags = merge(local.common_tags, {
    Tier         = "Application"
    ResourceType = "InternalLoadBalancer"
  })
}

# ---------------------------------------------------
# APP VM SCALE SET
# ---------------------------------------------------

module "app_vmss" {
  source = "./modules/vmss"

  vmss_name           = "vmss-${local.naming_prefix}-app"
  location            = var.location
  resource_group_name = module.app_resource_group.name

  subnet_id = module.app_spoke_network.subnet_ids["AppSubnet"]
  load_balancer_backend_address_pool_ids = [
    module.internal_load_balancer.backend_address_pool_id
  ]

  vm_size        = var.app_vmss_vm_size
  instance_count = var.vmss_instance_count

  admin_username = var.vm_admin_username
  admin_password = var.vm_admin_password

  depends_on = [
    module.internal_load_balancer
  ]

  tags = merge(local.common_tags, {
    Tier         = "Application"
    ResourceType = "VirtualMachineScaleSet"
  })
}


# ---------------------------------------------------
# Azure Monitor Autoscale - App VMSS
# ---------------------------------------------------

module "app_vmss_autoscale" {
  source = "./modules/autoscale"

  name                = "autoscale-${local.naming_prefix}-app"
  profile_name        = "app-vmss-default-profile"
  resource_group_name = module.app_resource_group.name
  location            = var.location
  target_resource_id  = module.app_vmss.vmss_id

  default_capacity = 1
  minimum_capacity = 1
  maximum_capacity = 4

  scale_out_cpu_threshold = 70
  scale_in_cpu_threshold  = 30

  scale_out_time_window = "PT10M"
  scale_in_time_window  = "PT15M"

  tags = local.common_tags
}

module "bastion" {
  source = "./modules/bastion"

  bastion_name        = "bas-${local.naming_prefix}-hub"
  public_ip_name      = "pip-${local.naming_prefix}-bastion"
  location            = module.hub_resource_group.location
  resource_group_name = module.hub_resource_group.name
  subnet_id           = module.hub_network.subnet_ids["AzureBastionSubnet"]

  sku         = var.bastion_sku
  scale_units = var.bastion_scale_units

  tags = local.common_tags
}

# ---------------------------------------------------
# App VMSS - Key Vault Secrets Access
# ---------------------------------------------------

resource "azurerm_role_assignment" "app_vmss_key_vault_secrets" {
  scope                = module.key_vault.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.app_vmss.vmss_identity_principal_id
  principal_type       = "ServicePrincipal"
}

# ---------------------------------------------------
# Hub Application Gateway - WAF_v2
# ---------------------------------------------------

module "application_gateway" {
  source = "./modules/application-gateway"

  application_gateway_name = "agw-${local.naming_prefix}-hub"
  public_ip_name           = "pip-${local.naming_prefix}-agw"
  waf_policy_name          = "wafp-${local.naming_prefix}-hub"

  location            = var.location
  resource_group_name = module.hub_resource_group.name
  min_capacity        = var.application_gateway_min_capacity
  max_capacity        = var.application_gateway_max_capacity
  health_probe_host   = var.application_gateway_health_probe_host
  health_probe_path   = var.application_gateway_health_probe_path

  subnet_id = module.hub_network.subnet_ids["ApplicationGatewaySubnet"]

  backend_address_pool_name         = "bepool-${local.naming_prefix}-web"
  backend_address_pool_ip_addresses = local.web_vmss_private_ip_addresses

  tags = merge(local.common_tags, {
    Tier         = "Network"
    ResourceType = "ApplicationGateway"
  })
}

# ---------------------------------------------------
# Azure Monitor Autoscale - Web VMSS
# ---------------------------------------------------

module "web_vmss_autoscale" {
  source = "./modules/autoscale"

  name                = "autoscale-${local.naming_prefix}-web"
  profile_name        = "web-vmss-default-profile"
  resource_group_name = module.web_resource_group.name
  location            = var.location
  target_resource_id  = module.web_vmss.vmss_id

  default_capacity = 1
  minimum_capacity = 1
  maximum_capacity = 4

  scale_out_cpu_threshold = 70
  scale_in_cpu_threshold  = 30

  scale_out_time_window = "PT10M"
  scale_in_time_window  = "PT15M"

  tags = local.common_tags
}

# ---------------------------------------------------
# Web Virtual Machine Scale Set
# ---------------------------------------------------

module "web_vmss" {
  source = "./modules/vmss"

  vmss_name           = "vmss-${local.naming_prefix}-web"
  location            = var.location
  resource_group_name = module.web_resource_group.name

  subnet_id = module.web_spoke_network.web_subnet_id

  # Connect Web VMSS to Hub Application Gateway
  #application_gateway_backend_address_pool_ids = [
  #  module.application_gateway.backend_address_pool_id
  #]

  # No Internal Load Balancer for Web VMSS
  load_balancer_backend_address_pool_ids = []

  vm_size        = var.web_vmss_vm_size
  instance_count = var.vmss_instance_count

  admin_username = var.vm_admin_username
  admin_password = var.vm_admin_password

  depends_on = [
    module.web_nsg
  ]

  tags = merge(local.common_tags, {
    Tier         = "Web"
    ResourceType = "VirtualMachineScaleSet"
  })
}

# ---------------------------------------------------
# Read Web VMSS Instance Private IP Addresses
# ---------------------------------------------------

data "azurerm_virtual_machine_scale_set" "web" {
  name                = "vmss-${local.naming_prefix}-web"
  resource_group_name = module.web_resource_group.name

  depends_on = [
    module.web_vmss
  ]
}

# ---------------------------------------------------
# Centralized Azure Monitoring
# ---------------------------------------------------

module "monitoring" {
  source = "./modules/monitoring"

  name                            = "law-${local.naming_prefix}-monitor"
  name_prefix                     = "dcr-${local.naming_prefix}-linux"
  resource_group_name             = module.monitor_resource_group.name
  location                        = var.location
  firewall_resource_id            = module.hub_firewall.firewall_id
  application_gateway_resource_id = module.application_gateway.application_gateway_id
  web_vmss_id                     = module.web_vmss.vmss_id
  app_vmss_id                     = module.app_vmss.vmss_id
  alert_email                     = local.alert_email

  sku               = "PerGB2018"
  retention_in_days = 30
  daily_quota_gb    = 2

  tags = local.common_tags
}


# ---------------------------------------------------
# Web VMSS Custom Script Extension
# ---------------------------------------------------

resource "azurerm_virtual_machine_scale_set_extension" "web_bootstrap" {
  name                         = "web-bootstrap"
  virtual_machine_scale_set_id = module.web_vmss.vmss_id

  publisher            = "Microsoft.Azure.Extensions"
  type                 = "CustomScript"
  type_handler_version = "2.1"

  auto_upgrade_minor_version = true

  # Rerun the bootstrap when the rendered script changes
  force_update_tag = substr(
    sha256(local.web_bootstrap_script),
    0,
    50
  )

  # Execute the complete rendered bootstrap script
  protected_settings = jsonencode({
    script = base64encode(local.web_bootstrap_script)
  })

  depends_on = [
    module.monitoring
  ]
}


# ---------------------------------------------------
# App VMSS Custom Script Extension
# ---------------------------------------------------

resource "azurerm_virtual_machine_scale_set_extension" "app_bootstrap" {
  count                        = var.enable_app_vmss_bootstrap ? 1 : 0
  name                         = "app-bootstrap"
  virtual_machine_scale_set_id = module.app_vmss.vmss_id

  publisher            = "Microsoft.Azure.Extensions"
  type                 = "CustomScript"
  type_handler_version = "2.1"

  auto_upgrade_minor_version = true

  # Rerun the bootstrap when the rendered script changes
  force_update_tag = substr(
    sha256(local.app_bootstrap_script),
    0,
    50
  )

  # Execute the complete rendered bootstrap script
  protected_settings = jsonencode({
    script = base64encode(local.app_bootstrap_script)
  })

  # Wait for Key Vault access and monitoring dependencies
  depends_on = [
    azurerm_role_assignment.app_vmss_key_vault_secrets,
    module.monitoring,
    module.sql_database
  ]
}