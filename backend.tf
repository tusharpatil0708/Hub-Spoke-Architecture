terraform {
  backend "azurerm" {
    resource_group_name  = "TerraformStateFile"
    storage_account_name = "terraformstatefile237"
    container_name       = "tfstate"
    key                  = "hubandspoke-dev.tfstate"

    use_azuread_auth = true
  }
}