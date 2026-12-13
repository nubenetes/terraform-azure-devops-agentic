terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Day-0 Bootstrap initializes on local state first, then migrates into the
  # newly created remote container using scripts/day0-bootstrap-tfstate-and-oidc.sh --migrate-state:
  # backend "azurerm" {
  #   resource_group_name  = "rg-azuredevops-pro"
  #   storage_account_name = "sttfstateenterprisepro"
  #   container_name       = "citfstatefilespro"
  #   key                  = "day0-bootstrap.tfstate"
  #   use_oidc             = true
  #   use_azuread_auth     = true
  # }
}

provider "azurerm" {
  resource_provider_registrations = "none"
  subscription_id                 = var.azure_subscription_devops
  use_oidc                        = true
  storage_use_azuread             = true

  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}
