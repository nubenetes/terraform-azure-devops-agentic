
#################################
# Azure Subscription
#################################
variable "azure_subscription_unitedstates" {
  description = "The azure subscription ID with Terraform apply"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000" # Enterprise Example-DevOps-Subscription
}
variable "azure_subscription_europe" {
  description = "The azure subscription ID with Terraform apply"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000" # Enterprise Example-DevOps-Subscription
}
variable "azure_subscription_manualinfra" {
  description = "Azure Subscription ID hosting shared manual infrastructure (wildcard certificates Key Vault and top-level DNS zone)"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

#################################
# Azure Location
# Azure Region Codes: https://blog.nicholasrogoff.com/2000/01/01/cloud-resource-naming-convention-azure/
#################################
variable "location_europe" {
  description = "Azure Region where all these resources will be provisioned"
  type        = string
  default     = "northeurope"
}
variable "location_unitedstates" {
  description = "Azure Region where all these resources will be provisioned"
  type        = string
  default     = "centralus"
}
variable "location_code_europe" {
  description = "Azure Region Code - Short name of location var"
  type        = string
  default     = "ne"
}
variable "location_code_unitedstates" {
  description = "Azure Region Code - Short name of location var"
  type        = string
  default     = "cus"
}

######################################
# Feature Flags: 
# Deploy on Azure Europe Region
# Deploy on Azure United States Region
######################################
variable "deploy_Europe" {
  description = "Feature Flag: Do we deploy on Azure Europe Region?"
  type        = string #bool  
  default     = "true"
}
variable "deploy_United_States" {
  description = "Feature Flag: Do we deploy on Azure United States Region?"
  type        = string #bool
  default     = "false"
}

#################################
# RG Prefix
#################################
# RG Prefix
variable "rg_prefix" {
  description = "The prefix which should be used for all rg resources"
  type        = string
  default     = "rg"
}

#################################
# Azure Environment Name
#################################
variable "environment" {
  type        = string
  description = "This variable defines the Environment"
  nullable    = false
  #default = "eng" 

  validation {
    condition     = contains(["eng", "pro"], var.environment)
    error_message = "The environment must be either 'eng' or 'pro'."
  }
}

#################################
# Azure DevOps Git Branch Name
#################################
variable "gitbranch" {
  description = "This variable defines the git branch name on Azure DevOps Repo"
  type        = string
  default     = "develop"
  nullable    = false

  validation {
    condition     = contains(["develop", "main"], var.gitbranch)
    error_message = "The gitbranch must be either 'develop' or 'main'."
  }
}

###################
# AAD Tenant ID
###################
variable "aad_tenant_id" {
  type        = string
  description = "This variable defines AAD Tenant ID"
  default     = "00000000-0000-0000-0000-000000000000"
}

#############
# Azure VNet
#############

variable "vnet_cidr" {
  description = "VNet CIDR"
  type        = string
  #default = "10.20.0.0/24"
  default = "10.10.0.0/24"

  validation {
    condition     = can(cidrhost(var.vnet_cidr, 0))
    error_message = "The vnet_cidr value must be a valid IPv4 CIDR block."
  }
}

variable "subnet_cidr" {
  description = "Subnet CIDR"
  type        = string
  #default = "10.20.0.0/27"
  default = "10.10.0.0/27"

  validation {
    condition     = can(cidrhost(var.subnet_cidr, 0))
    error_message = "The subnet_cidr value must be a valid IPv4 CIDR block."
  }
}

#######################
# DNS
#######################
variable "dns_parent_zone" {
  description = "DNS Parent Zone"
  type        = string
  default     = "enterprise.com" # Don't change this
}
variable "dns_child_zone" {
  description = "DNS Child Zone override from environment .tfvars"
  type        = string
  default     = ""

  validation {
    condition = (
      var.dns_child_zone == "" ||
      (var.gitbranch == "develop" && contains(["eng", "deng"], var.dns_child_zone)) ||
      (var.gitbranch == "main" && contains(["eng", "apps"], var.dns_child_zone))
    )
    error_message = "On 'develop' branch dns_child_zone must be 'eng' (or legacy 'deng'); on 'main' branch it must be 'eng' or 'apps'."
  }
}
variable "dns_child_zone_eng" {
  description = "DNS Child Zone"
  type        = string
  default     = "eng"
}
variable "dns_child_zone_pro" {
  description = "DNS Child Zone"
  type        = string
  default     = "apps"
}
variable "dns_prefix" {
  description = "A prefix for any dns based resources"
  type        = string
  default     = "si" # shared infra
}

#################################
# Enterprise Product: Shared Infra
#################################
variable "Enterprise_product" {
  type        = string
  description = "This variable defines the product"
  default     = "sharedinfra"
}


#################################
# AKS
# Define Input Variables
# 1. Azure Location (CentralUS)
# 2. Azure Resource Group Name 
# 3. Azure AKS Environment Name (Dev, QA, Prod)
#################################

variable "kubernetes_version" {
  type        = string
  default     = "1.30"
  description = "This variable defines the kubernetes version in AKS"
}

# Azure Location
# variable "aks_location_europe" {
#   type = string
#   description = "Azure Region where all these resources will be provisioned"
#   default = "North Europe"
# }
# Azure Resource Group Name
# variable "aks_resource_group_name" {
#   type = string
#   description = "Azure Resource Group Name"
#   default = "rg-aks"
# }
# AKS Input Variables
variable "ssh_public_key" {
  #default = "~/.ssh/aks-prod-sshkeys-terraform/aksprodsshkey.pub"
  description = "This variable defines the SSH Public Key for Linux k8s Worker nodes"
  type        = string
  default     = ""
}

variable "secret_aks_kube_config_host_europe" {
  description = "aks_kube_config_host"
  type        = string
  sensitive   = true
  default     = "rg-sharedinfra-aks-neeng-b360a135.hcp.northeurope.azmk8s.io:443"
}

variable "secret_aks_kube_admin_config_client_certificate_europe" {
  description = "aks_kube_config_client_certificate"
  type        = string
  sensitive   = true
  default     = "value"
}

variable "secret_aks_kube_admin_config_client_key_europe" {
  description = "aks_kube_config_client_key"
  type        = string
  sensitive   = true
  default     = "value"
}

variable "secret_aks_kube_config_cluster_ca_certificate_europe" {
  description = "aks_kube_config_cluster_ca_certificate"
  type        = string
  sensitive   = true
  default     = "value"
}

variable "secret_aks_kube_config_host_unitedstates" {
  description = "aks_kube_config_host"
  type        = string
  sensitive   = true
  default     = "rg-sharedinfra-aks-cuseng-16e7a689.hcp.centralus.azmk8s.io:443"
}

variable "secret_aks_kube_admin_config_client_certificate_unitedstates" {
  description = "aks_kube_config_client_certificate"
  type        = string
  sensitive   = true
  default     = "value"
}

variable "secret_aks_kube_admin_config_client_key_unitedstates" {
  description = "aks_kube_config_client_key"
  type        = string
  sensitive   = true
  default     = "value"
}

variable "secret_aks_kube_config_cluster_ca_certificate_unitedstates" {
  description = "aks_kube_config_cluster_ca_certificate"
  type        = string
  sensitive   = true
  default     = "value"
}


#################################
# Azure Container Registry
#################################
# variable "acr_name_europe" {
#   description = "Azure Container Registry Name - Europe"
#   type        = string
#   default     = "enterprisedevappcrEurope"
# }
# variable "acr_name_unitedstates" {
#   description = "Azure Container Registry Name - United States"
#   type        = string
#   default     = "enterprisedevappcrUnitedStates"
# }


########################################
# AKS Users
########################################
variable "aks_administrators" {
  description = "List of Admins with access to AKS (cluster-admin role)"
  type        = list(string)
  default = [
    "cloud-admin@example.com",
  ]
}

variable "aks_developers" {
  description = "List of Developers with access to AKS (admin role to development namespaces)"
  type        = list(string)
  default = [
    "cloud-admin@example.com",
  ]
}

################################################################################
# CAF-2026 Hub-Spoke Networking & Defender Feature Flags
################################################################################

variable "enable_hub_network" {
  description = "Feature Flag: Deploy CAF-2026 Regional Hub Virtual Network, NAT Gateway, NSGs & Private DNS Zones"
  type        = bool
  default     = true
}

variable "hub_vnet_cidr_europe" {
  description = "Non-overlapping Hub VNet CIDR for North Europe (avoiding 10.0.0.0/19, 10.10.0.0/24, 10.240.0.0/16)"
  type        = string
  default     = "10.100.0.0/22"

  validation {
    condition     = can(cidrhost(var.hub_vnet_cidr_europe, 0))
    error_message = "hub_vnet_cidr_europe must be a valid IPv4 CIDR block."
  }
}

variable "hub_vnet_cidr_unitedstates" {
  description = "Non-overlapping Hub VNet CIDR for Central US (avoiding 10.0.0.0/19, 10.10.0.0/24, 10.240.0.0/16)"
  type        = string
  default     = "10.101.0.0/22"

  validation {
    condition     = can(cidrhost(var.hub_vnet_cidr_unitedstates, 0))
    error_message = "hub_vnet_cidr_unitedstates must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "Availability Zones for Hub Firewall & zone-aware resources"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "enable_nat_gateway" {
  description = "Enable Regional Hub NAT Gateway"
  type        = bool
  default     = true
}

variable "enable_azure_firewall" {
  description = "Opt-in Azure Firewall & Firewall Policy in the Regional Hub (false by default for FinOps)"
  type        = bool
  default     = false
}

variable "firewall_sku_tier" {
  description = "Azure Firewall SKU tier ('Standard' or 'Premium')"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.firewall_sku_tier)
    error_message = "firewall_sku_tier must be either 'Standard' or 'Premium'."
  }
}

variable "enable_private_dns_zones" {
  description = "Deploy centralized Azure Private Link DNS zones in the Regional Hub"
  type        = bool
  default     = true
}

variable "defender_pricing_tier" {
  description = "Override Microsoft Defender for Cloud pricing tier ('Free' or 'Standard'); auto-selects Standard on pro when empty"
  type        = string
  default     = ""

  validation {
    condition     = contains(["", "Free", "Standard"], var.defender_pricing_tier)
    error_message = "defender_pricing_tier must be empty, 'Free', or 'Standard'."
  }
}

variable "purge_soft_delete_on_destroy" {
  description = "Allow Terraform provider to purge soft-deleted Key Vaults on destroy (false recommended by WAF 2026)"
  type        = bool
  default     = false
}

variable "enable_finops_budgets" {
  description = "Deploy FinOps subscription consumption budget alerts (80% actual, 100% actual, 110% forecasted)"
  type        = bool
  default     = true
}

variable "monthly_budget_amount" {
  description = "Monthly subscription budget cap in billing currency for FinOps cost governance"
  type        = number
  default     = 5000
}

variable "enable_amba_alerts" {
  description = "Provision Azure Monitor Baseline Alerts (AMBA) platform Action Group"
  type        = bool
  default     = true
}

variable "enable_diagnostic_settings" {
  description = "Route Hub Azure Firewall diagnostics logs and metrics to Platform Log Analytics"
  type        = bool
  default     = true
}

variable "enable_resource_locks" {
  description = "Enable CanNotDelete management locks on Production Hub VNets"
  type        = bool
  default     = false
}
