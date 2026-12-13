locals {

  # --------------------------------
  # Project Naming Configuration
  # --------------------------------

  naming_prefix = "${var.environment}-${var.region_code}"

  # --------------------------------
  # Common Resource Tags
  # --------------------------------

  common_tags = {
    Project        = var.project_name
    Environment    = var.environment
    ManagedBy      = "Terraform"
    Owner          = var.owner
    CostCenter     = var.cost_center
    Workload       = "EnterpriseLandingZone"
    Application    = "HubAndSpokePlatform"
    DeploymentType = "PersonalLab"
    Lifecycle      = "Temporary"
    Region         = var.location
  }
}

locals {
  alert_email = var.alert_email
}

locals {
  # --------------------------------
  # Web VMSS Application Configuration
  # --------------------------------

  web_nginx_config = templatefile(
    "${path.root}/application/web/nginx/default",
    {
      app_internal_lb_ip = module.internal_load_balancer.frontend_private_ip
    }
  )

  web_frontend_html_base64 = filebase64(
    "${path.root}/application/web/index.html"
  )

  web_nginx_config_base64 = base64encode(
    local.web_nginx_config
  )

  # --------------------------------
  # Web VMSS Bootstrap Configuration
  # --------------------------------

  web_bootstrap_script = templatefile(
    "${path.root}/scripts/web-vmss-bootstrap.sh",
    {
      web_frontend_html_base64 = local.web_frontend_html_base64
      web_nginx_config_base64  = local.web_nginx_config_base64
    }
  )
}


locals {
  # --------------------------------
  # App VMSS Application Configuration
  # --------------------------------

  app_docker_image = "tusharpatil07/azure-flask-api:1.1"

  app_container_name = "azure-flask-api"

  app_port = 5000

  app_health_check_path = "/health/live"

  app_db_driver = "ODBC Driver 18 for SQL Server"

  # --------------------------------
  # Web VMSS Private IP Addresses
  # --------------------------------

  web_vmss_private_ip_addresses = flatten([
    for instance in data.azurerm_virtual_machine_scale_set.web.instances :
    instance.private_ip_addresses
  ])

  # --------------------------------
  # Key Vault Secret Names
  # --------------------------------

  app_key_vault_secrets = {
    dockerhub_username = "dockerhub-username"
    dockerhub_token    = "dockerhub-pull-token"
    sql_username       = "sql-username"
    sql_password       = "sql-password"
  }

  # --------------------------------
  # App VMSS Bootstrap Configuration
  # --------------------------------

  app_bootstrap_script = templatefile(
    "${path.root}/scripts/app-vmss-bootstrap.sh",
    {
      key_vault_uri     = trimsuffix(module.key_vault.key_vault_uri, "/")
      docker_image      = local.app_docker_image
      container_name    = local.app_container_name
      app_port          = local.app_port
      health_check_path = local.app_health_check_path
      db_server         = module.sql_database.sql_server_fully_qualified_domain_name
      db_name           = module.sql_database.sql_database_name
      db_driver         = local.app_db_driver

      dockerhub_username_secret = local.app_key_vault_secrets.dockerhub_username
      dockerhub_token_secret    = local.app_key_vault_secrets.dockerhub_token
      sql_username_secret       = local.app_key_vault_secrets.sql_username
      sql_password_secret       = local.app_key_vault_secrets.sql_password
    }
  )
}

