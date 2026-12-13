project_name = "HubAndSpoke"

environment = "dev"

location = "Korea Central"

region_code = "krc"

owner = "CloudEngineering"

cost_center = "Personal-Cloud-Lab"


hub_vnet_address_space = ["10.0.0.0/16"]

hub_subnets = {
  AzureFirewallSubnet      = "10.0.0.0/26"
  ApplicationGatewaySubnet = "10.0.1.0/24"
  AzureBastionSubnet       = "10.0.2.0/26"
  ManagementSubnet         = "10.0.3.0/24"
}

web_vnet_address_space = ["10.1.0.0/16"]

web_subnet_name           = "WebSubnet"
web_subnet_address_prefix = "10.1.1.0/24"

app_vnet_address_space = ["10.2.0.0/16"]

app_subnets = {
  AppSubnet                  = "10.2.1.0/24"
  InternalLoadBalancerSubnet = "10.2.2.0/24"
}

db_vnet_address_space = ["10.3.0.0/16"]

db_subnet_name           = "PrivateEndpointSubnet"
db_subnet_address_prefix = "10.3.1.0/24"


allow_virtual_network_access = true
allow_forwarded_traffic      = true

web_nsg_rules = {
  Allow-ApplicationGateway-HTTP = {
    priority               = 100
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Tcp"
    source_address_prefix  = "10.0.1.0/24"
    destination_port_range = "80"
  }

  Allow-Bastion-SSH = {
    priority               = 110
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Tcp"
    source_address_prefix  = "10.0.2.0/26"
    destination_port_range = "22"
  }

  Deny-Other-VNet-Traffic = {
    priority               = 4000
    direction              = "Inbound"
    access                 = "Deny"
    protocol               = "*"
    source_address_prefix  = "VirtualNetwork"
    destination_port_range = "*"
  }
}


app_nsg_rules = {

  Allow-Web-Application-5000 = {
    priority               = 105
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Tcp"
    source_address_prefix  = "10.1.1.0/24"
    destination_port_range = "5000"
  }

  Allow-AzureLoadBalancer-Probe-5000 = {
    priority               = 106
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Tcp"
    source_address_prefix  = "AzureLoadBalancer"
    destination_port_range = "5000"
  }

  Allow-Bastion-SSH = {
    priority               = 120
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Tcp"
    source_address_prefix  = "10.0.2.0/26"
    destination_port_range = "22"
  }

  Deny-Other-VNet-Traffic = {
    priority               = 4000
    direction              = "Inbound"
    access                 = "Deny"
    protocol               = "*"
    source_address_prefix  = "VirtualNetwork"
    destination_port_range = "*"
  }
}

db_nsg_rules = {
  Allow-App-SQL-1433 = {
    priority               = 100
    direction              = "Inbound"
    access                 = "Allow"
    protocol               = "Tcp"
    source_address_prefix  = "10.2.1.0/24"
    destination_port_range = "1433"
  }

  Deny-Other-VNet-Traffic = {
    priority               = 4000
    direction              = "Inbound"
    access                 = "Deny"
    protocol               = "*"
    source_address_prefix  = "VirtualNetwork"
    destination_port_range = "*"
  }
}

#Azure region-specific Monitor endpoint
azure_monitor_destination_fqdns = [
  "global.handler.control.monitor.azure.com",
  "koreacentral.handler.control.monitor.azure.com",
  "global.prod.microsoftmetrics.com",
  "4f0bf4bf-9217-473f-8d8c-3f300f6aedd3.ods.opinsights.azure.com"
]

#Vault name endpoint
key_vault_destination_fqdns = [
  "kv-hs-dev-krc-security.vault.azure.net"
]

outbound_source_addresses = [
  "10.1.1.0/24", # Web Spoke
  "10.2.1.0/24"  # App Spoke
]
default_route_address_prefix = "0.0.0.0/0"

app_vmss_vm_size    = "Standard_B2ts_v2"
vmss_instance_count = 1
web_vmss_vm_size    = "Standard_B2ts_v2"

key_vault_allowed_ip_addresses = [
  "135.13.134.73/32",
  "20.249.11.201/32"
]

sql_database_sku_name    = "Basic"
sql_database_max_size_gb = 2

bastion_sku         = "Basic"
bastion_scale_units = 2

application_gateway_min_capacity      = 2
application_gateway_max_capacity      = 5
application_gateway_health_probe_host = "127.0.0.1"
application_gateway_health_probe_path = "/"