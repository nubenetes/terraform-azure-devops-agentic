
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
}

variable "subnet_cidr" {
  description = "Subnet CIDR"
  type        = string
  #default = "10.20.0.0/27"
  default = "10.10.0.0/27"
}

variable "aks_vnet_cidr" {
  description = "Non-overlapping address space for the AKS Virtual Network"
  type        = string
  default     = "10.240.0.0/16"
}

variable "aks_api_server_subnet_cidr" {
  description = "CIDR block for the delegated AKS API Server VNet integration subnet"
  type        = string
  default     = "10.240.0.0/28"
}

variable "aks_nodes_subnet_cidr" {
  description = "CIDR block for the AKS nodes data-plane subnet"
  type        = string
  default     = "10.240.32.0/19"
}

variable "aks_pods_subnet_cidr" {
  description = "CIDR block for the AKS pods data-plane subnet"
  type        = string
  default     = "10.240.64.0/19"
}

variable "aks_service_cidr" {
  description = "Kubernetes service CIDR (must not overlap VNet node/pod subnets)"
  type        = string
  default     = "10.0.0.0/19"
}

variable "aks_dns_service_ip" {
  description = "CoreDNS service IP within aks_service_cidr"
  type        = string
  default     = "10.0.0.10"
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

  validation {
    condition     = can(regex("^1\\.(2[8-9]|3[0-9])(\\.[0-9]+)?$", var.kubernetes_version))
    error_message = "The kubernetes_version must be a supported Kubernetes version (1.28+)."
  }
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
#   description = "This variable defines the Resource Group"
#   default = "rg-aks"
# }
# AKS Input Variables
variable "ssh_public_key" {
  #default = "~/.ssh/aks-prod-sshkeys-terraform/aksprodsshkey.pub"
  description = "This variable defines the SSH Public Key for Linux k8s Worker nodes"
  type        = string
  default     = ""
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

########################################
# Service Principals
########################################
variable "service_principals_with_aad_aks_cluster_admin_role" {
  description = "List of Service Principals with Cluster Admin Role to AKS"
  type        = list(string)
  default = [
    "sp-day2ops-Enterprise-devops",
  ]
}

################################################################################
# CAF-2026 & Azure WAF 2026 Hardening Variables
################################################################################

variable "availability_zones" {
  description = "Availability Zones for Multi-AZ AKS system and user node pools"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "aks_sku_tier" {
  description = "AKS Control Plane SLA SKU tier ('Free' or 'Standard'); defaults to Standard in pro and Free in eng when empty"
  type        = string
  default     = ""

  validation {
    condition     = contains(["", "Free", "Standard", "Premium"], var.aks_sku_tier)
    error_message = "aks_sku_tier must be empty, 'Free', 'Standard', or 'Premium'."
  }
}

variable "aks_local_account_disabled" {
  description = "Disable Kubernetes local accounts to enforce pure Microsoft Entra ID RBAC authentication"
  type        = bool
  default     = true
}

variable "aks_network_data_plane" {
  description = "AKS eBPF / data plane engine ('cilium' or 'azure')"
  type        = string
  default     = "cilium"

  validation {
    condition     = contains(["cilium", "azure"], var.aks_network_data_plane)
    error_message = "aks_network_data_plane must be 'cilium' or 'azure'."
  }
}

variable "aks_network_policy" {
  description = "AKS Kubernetes NetworkPolicy engine ('cilium', 'azure', or 'calico')"
  type        = string
  default     = "cilium"

  validation {
    condition     = contains(["cilium", "azure", "calico"], var.aks_network_policy)
    error_message = "aks_network_policy must be 'cilium', 'azure', or 'calico'."
  }
}

variable "aks_network_plugin_mode" {
  description = "Set to 'overlay' for Azure CNI Overlay mode, or null for Azure CNI Dynamic Pod IP Allocation"
  type        = string
  default     = null

  validation {
    condition     = var.aks_network_plugin_mode == null || var.aks_network_plugin_mode == "overlay"
    error_message = "aks_network_plugin_mode must be null or 'overlay'."
  }
}

variable "aks_pod_overlay_cidr" {
  description = "Pod CIDR used exclusively when aks_network_plugin_mode = 'overlay'"
  type        = string
  default     = "10.244.0.0/16"
}

variable "enable_aks_defender" {
  description = "Enable Microsoft Defender for Containers integration on AKS (always enabled automatically in pro)"
  type        = bool
  default     = false
}

variable "enable_hub_peering" {
  description = "Opt-in VNet Peering between the AKS Spoke VNet and Regional Hub VNet"
  type        = bool
  default     = false
}

variable "hub_vnet_id_europe" {
  description = "Resource ID of the North Europe Hub VNet for AKS spoke peering"
  type        = string
  default     = ""
}

variable "hub_vnet_id_us" {
  description = "Resource ID of the Central US Hub VNet for AKS spoke peering"
  type        = string
  default     = ""
}

variable "enable_forced_tunneling" {
  description = "Opt-in Zero-Trust Forced Tunneling UDR (0.0.0.0/0 -> Azure Firewall in Hub)"
  type        = bool
  default     = false
}

variable "hub_firewall_private_ip" {
  description = "Private IP address of the Regional Hub Azure Firewall next-hop"
  type        = string
  default     = ""
}

variable "purge_soft_delete_on_destroy" {
  description = "Allow Terraform provider to purge soft-deleted Key Vaults on destroy (false recommended by WAF 2026)"
  type        = bool
  default     = false
}

variable "enable_diagnostic_settings" {
  description = "Attach Azure Monitor Diagnostic Settings to the AKS control plane"
  type        = bool
  default     = true
}

variable "enable_amba_alerts" {
  description = "Provision Azure Monitor Baseline Alerts (AMBA) for AKS CPU and memory"
  type        = bool
  default     = true
}

variable "enable_finops_budgets" {
  description = "Provision FinOps resource group consumption budget alerts for AKS"
  type        = bool
  default     = true
}

variable "monthly_budget_amount" {
  description = "Monthly AKS Resource Group FinOps budget threshold in billing currency"
  type        = number
  default     = 2500
}

variable "enable_resource_locks" {
  description = "Enable CanNotDelete lock on Production AKS Log Analytics Workspace"
  type        = bool
  default     = false
}