
resource "azurerm_public_ip" "firewall_public_ip" {
  name                = var.public_ip_name
  location            = var.location
  resource_group_name = var.resource_group_name

  allocation_method = "Static"
  sku               = "Standard"
  ip_version        = "IPv4"

  tags = var.tags
}


resource "azurerm_firewall_policy" "hub_firewall_policy" {
  name                = var.firewall_policy_name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku = "Standard"

  dns {
    proxy_enabled = true
  }

  tags = var.tags
}

resource "azurerm_firewall" "hub_firewall" {
  name                = var.firewall_name
  location            = var.location
  resource_group_name = var.resource_group_name

  sku_name           = "AZFW_VNet"
  sku_tier           = "Standard"
  firewall_policy_id = azurerm_firewall_policy.hub_firewall_policy.id

  ip_configuration {
    name                 = "firewall-ip-configuration"
    subnet_id            = var.firewall_subnet_id
    public_ip_address_id = azurerm_public_ip.firewall_public_ip.id
  }

  tags = var.tags
}

# ---------------------------------------------------
# Azure Firewall - Outbound Application Rule Collection
# ---------------------------------------------------

resource "azurerm_firewall_policy_rule_collection_group" "outbound_application" {
  name               = "rcg-outbound-application"
  firewall_policy_id = azurerm_firewall_policy.hub_firewall_policy.id
  priority           = 100

  application_rule_collection {
    name     = "arc-allow-approved-outbound"
    priority = 100
    action   = "Allow"

    # Ubuntu package repositories
    rule {
      name             = "allow-ubuntu-repositories"
      description      = "Allow Ubuntu package updates and security repositories"
      source_addresses = var.outbound_source_addresses

      destination_fqdns = [
        "archive.ubuntu.com",
        "azure.archive.ubuntu.com",
        "security.ubuntu.com",
        "ports.ubuntu.com"
      ]

      protocols {
        type = "Http"
        port = 80
      }

      protocols {
        type = "Https"
        port = 443
      }
    }

    # Microsoft Linux packages
    rule {
      name             = "allow-microsoft-packages"
      description      = "Allow Microsoft Linux package repositories"
      source_addresses = var.outbound_source_addresses

      destination_fqdns = [
        "packages.microsoft.com"
      ]

      protocols {
        type = "Https"
        port = 443
      }
    }

    # Docker installation and image registry
    rule {
      name             = "allow-docker-registry"
      description      = "Allow Docker installation and Docker Hub image downloads"
      source_addresses = var.outbound_source_addresses

      destination_fqdns = [
        "download.docker.com",
        "registry-1.docker.io",
        "auth.docker.io",
        "production.cloudflare.docker.com",
        "production.cloudfront.docker.com"
      ]

      protocols {
        type = "Https"
        port = 443
      }
    }

    # GitHub configuration and deployment downloads
    rule {
      name             = "allow-github-configuration"
      description      = "Allow GitHub repositories and release downloads"
      source_addresses = var.outbound_source_addresses

      destination_fqdns = [
        "github.com",
        "raw.githubusercontent.com",
        "objects.githubusercontent.com",
        "release-assets.githubusercontent.com",
        "codeload.github.com"
      ]

      protocols {
        type = "Https"
        port = 443
      }
    }

    # Azure Monitor Agent and Log Analytics
    rule {
      name             = "allow-azure-monitor-agent"
      description      = "Allow Azure Monitor Agent control, configuration and telemetry ingestion"
      source_addresses = var.outbound_source_addresses

      destination_fqdns = var.azure_monitor_destination_fqdns

      protocols {
        type = "Https"
        port = 443
      }
    }


    # Azure Key Vault - Secure secret retrieval
    rule {
      name        = "allow-azure-key-vault"
      description = "Allow Web and App VMSS to retrieve secrets from Azure Key Vault"

      source_addresses = var.outbound_source_addresses

      destination_fqdns = var.key_vault_destination_fqdns

      protocols {
        type = "Https"
        port = 443
      }
    }

  }
}

# ---------------------------------------------------
# Azure Firewall - Web to App Network Rule Collection
# ---------------------------------------------------

resource "azurerm_firewall_policy_rule_collection_group" "web_to_app" {
  name               = "rcg-web-to-app"
  firewall_policy_id = azurerm_firewall_policy.hub_firewall_policy.id
  priority           = 200

  network_rule_collection {
    name     = "nrc-allow-web-to-app"
    priority = 100
    action   = "Allow"

    # Allow Web subnet to access the Internal Load Balancer
    rule {
      name                  = "allow-web-to-ilb-5000"
      description           = "Allow Web workload to access App through Internal Load Balancer"
      protocols             = ["TCP"]
      source_addresses      = [var.web_subnet_address_prefix]
      destination_addresses = [var.ilb_frontend_private_ip]
      destination_ports     = ["5000"]
    }
  }
}

# ---------------------------------------------------
# Azure Firewall - App to SQL Network Rule Collection
# ---------------------------------------------------

resource "azurerm_firewall_policy_rule_collection_group" "app_to_sql" {
  name               = "rcg-app-to-sql"
  firewall_policy_id = azurerm_firewall_policy.hub_firewall_policy.id
  priority           = 300

  network_rule_collection {
    name     = "nrc-allow-app-to-sql"
    priority = 100
    action   = "Allow"

    rule {
      name                  = "allow-app-to-sql-1433"
      description           = "Allow App subnet to access Azure SQL Private Endpoint"
      protocols             = ["TCP"]
      source_addresses      = [var.app_subnet_address_prefix]
      destination_addresses = [var.sql_private_endpoint_ip]
      destination_ports     = ["1433"]
    }
  }
}

