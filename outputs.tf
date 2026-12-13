output "resource_group_names" {
  description = "Names of the project Resource Groups"

  value = {
    hub     = module.hub_resource_group.name
    web     = module.web_resource_group.name
    app     = module.app_resource_group.name
    db      = module.db_resource_group.name
    monitor = module.monitor_resource_group.name
  }
}

output "web_spoke_virtual_network_name" {
  description = "Name of the Web Spoke Virtual Network"
  value       = module.web_spoke_network.virtual_network_name
}

output "web_spoke_virtual_network_id" {
  description = "Resource ID of the Web Spoke Virtual Network"
  value       = module.web_spoke_network.virtual_network_id
}

output "web_spoke_subnet_id" {
  description = "Resource ID of the Web Spoke subnet"
  value       = module.web_spoke_network.web_subnet_id
}


output "app_spoke_virtual_network_name" {
  description = "Name of the App Spoke Virtual Network"
  value       = module.app_spoke_network.virtual_network_name
}

output "app_spoke_virtual_network_id" {
  description = "Resource ID of the App Spoke Virtual Network"
  value       = module.app_spoke_network.virtual_network_id
}

output "app_spoke_subnet_ids" {
  description = "Resource IDs of the App Spoke subnets"
  value       = module.app_spoke_network.subnet_ids
}

output "db_spoke_virtual_network_name" {
  description = "Name of the DB Spoke Virtual Network"
  value       = module.db_spoke_network.virtual_network_name
}

output "db_spoke_virtual_network_id" {
  description = "Resource ID of the DB Spoke Virtual Network"
  value       = module.db_spoke_network.virtual_network_id
}

output "db_private_endpoint_subnet_id" {
  description = "Resource ID of the DB Private Endpoint subnet"
  value       = module.db_spoke_network.private_endpoint_subnet_id
}

output "vnet_peering_ids" {
  description = "Resource IDs of all Hub-Spoke VNet peerings"

  value = {
    hub_to_web = {
      outbound = module.hub_web_peering.hub_to_spoke_peering_id
      inbound  = module.hub_web_peering.spoke_to_hub_peering_id
    }

    hub_to_app = {
      outbound = module.hub_app_peering.hub_to_spoke_peering_id
      inbound  = module.hub_app_peering.spoke_to_hub_peering_id
    }

    hub_to_db = {
      outbound = module.hub_db_peering.hub_to_spoke_peering_id
      inbound  = module.hub_db_peering.spoke_to_hub_peering_id
    }
  }
}

output "network_security_group_ids" {
  description = "Resource IDs of the workload Network Security Groups"

  value = {
    web = module.web_nsg.network_security_group_id
    app = module.app_nsg.network_security_group_id
    db  = module.db_nsg.network_security_group_id
  }
}

output "network_security_group_names" {
  description = "Names of the workload Network Security Groups"

  value = {
    web = module.web_nsg.network_security_group_name
    app = module.app_nsg.network_security_group_name
    db  = module.db_nsg.network_security_group_name
  }
}


output "azure_firewall_id" {
  description = "Resource ID of Azure Firewall"
  value       = module.hub_firewall.firewall_id
}

output "azure_firewall_private_ip" {
  description = "Private IP address of Azure Firewall"
  value       = module.hub_firewall.firewall_private_ip
}

output "azure_firewall_public_ip" {
  description = "Public IP address of Azure Firewall"
  value       = module.hub_firewall.firewall_public_ip
}

output "azure_firewall_policy_id" {
  description = "Resource ID of Azure Firewall Policy"
  value       = module.hub_firewall.firewall_policy_id
}

output "web_route_table_id" {
  description = "Resource ID of the Web Spoke route table"
  value       = module.web_route_table.route_table_id
}

output "web_route_table_name" {
  description = "Name of the Web Spoke route table"
  value       = module.web_route_table.route_table_name
}

output "app_route_table_id" {
  description = "Resource ID of the App Spoke route table"
  value       = module.app_route_table.route_table_id
}

output "app_route_table_name" {
  description = "Name of the App Spoke route table"
  value       = module.app_route_table.route_table_name
}

output "db_route_table_id" {
  description = "Resource ID of the DB Spoke route table"
  value       = module.db_route_table.route_table_id
}

output "db_route_table_name" {
  description = "Name of the DB Spoke route table"
  value       = module.db_route_table.route_table_name
}

output "application_gateway_public_ip" {
  description = "Public IP of the Hub Application Gateway"
  value       = module.application_gateway.public_ip_address
}

output "application_gateway_id" {
  description = "Application Gateway resource ID"
  value       = module.application_gateway.application_gateway_id
}

output "web_vmss_name" {
  description = "Web Virtual Machine Scale Set name"
  value       = module.web_vmss.vmss_name
}

output "web_vmss_id" {
  description = "Web Virtual Machine Scale Set resource ID"
  value       = module.web_vmss.vmss_id
}

# ---------------------------------------------------
# Azure Key Vault Outputs
# ---------------------------------------------------

output "security_resource_group_name" {
  description = "Security Resource Group name"
  value       = module.security_resource_group.name
}

output "key_vault_name" {
  description = "Azure Key Vault name"
  value       = module.key_vault.key_vault_name
}

output "key_vault_id" {
  description = "Azure Key Vault resource ID"
  value       = module.key_vault.key_vault_id
}

output "key_vault_uri" {
  description = "Azure Key Vault URI"
  value       = module.key_vault.key_vault_uri
}