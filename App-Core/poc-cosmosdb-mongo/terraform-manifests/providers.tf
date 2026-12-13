terraform {
  required_version = ">= 1.9.0, < 2.0.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6.2"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.32.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.12.0"
    }
  }
  backend "azurerm" {}
}

provider "azurerm" {
  alias                           = "manualinfra"
  subscription_id                 = var.azure_subscription_manualinfra
  resource_provider_registrations = "none"
  features {}
}

provider "azurerm" {
  alias                           = "europe"
  subscription_id                 = var.azure_subscription_europe
  resource_provider_registrations = "none"
  features {
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

provider "azurerm" {
  alias                           = "us"
  subscription_id                 = var.azure_subscription_unitedstates
  resource_provider_registrations = "none"
  features {
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

provider "azuread" {
  tenant_id = var.aad_tenant_id
}

provider "kubernetes" {
  alias                  = "europe"
  host                   = local.deploy_Europe ? var.secret_aks_kube_config_host_europe : null
  cluster_ca_certificate = local.deploy_Europe && var.secret_aks_kube_config_cluster_ca_certificate_europe != "value" ? base64decode(var.secret_aks_kube_config_cluster_ca_certificate_europe) : null
  exec {
    api_version = "client.authentication.k8s.io/v1"
    command     = "/usr/bin/kubelogin"
    args = [
      "get-token",
      "--environment",
      "AzurePublicCloud",
      "--server-id",
      "6dae42f8-4368-4678-94ff-3960e28e3630",
      "--tenant-id",
      var.aad_tenant_id,
      "--login",
      "spn",
    ]
  }
}

provider "kubernetes" {
  alias                  = "us"
  host                   = local.deploy_United_States ? var.secret_aks_kube_config_host_unitedstates : null
  cluster_ca_certificate = local.deploy_United_States && var.secret_aks_kube_config_cluster_ca_certificate_unitedstates != "value" ? base64decode(var.secret_aks_kube_config_cluster_ca_certificate_unitedstates) : null
  exec {
    api_version = "client.authentication.k8s.io/v1"
    command     = "/usr/bin/kubelogin"
    args = [
      "get-token",
      "--environment",
      "AzurePublicCloud",
      "--server-id",
      "6dae42f8-4368-4678-94ff-3960e28e3630",
      "--tenant-id",
      var.aad_tenant_id,
      "--login",
      "spn",
    ]
  }
}
