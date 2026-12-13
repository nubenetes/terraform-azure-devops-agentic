# Define Input Variables
# 1. Azure Location (CentralUS)
# 2. Azure Resource Group Name
# 3. Azure AKS Environment Name (Dev, QA, Prod)

#################################
# Enterprise Product: AKS
#################################
variable "Enterprise_product" {
  description = "This variable defines the product"
  type        = string
  #default     = "aks" # Alternatives: app, appcore, core, etc
}

#################################
# RG Prefix
#################################
variable "rg_prefix" {
  description = "The prefix which should be used for all rg resources"
  type        = string
  #default     = "rg"
}

# Azure Location
variable "location" {
  type        = string
  description = "Azure Region where all these resources will be provisioned"
  #default = "North Europe"
}
variable "location_code" {
  description = "Azure Region Code - Short name of location var"
  type        = string
  #default     = "ne"
}

# Azure AKS Environment Name
variable "environment" {
  type        = string
  description = "This variable defines the Environment"
  #default = "dev"
}

#################################
# Azure DevOps Git Branch Name
#################################
variable "gitbranch" {
  description = "This variable defines the git branch name on Azure DevOps Repo"
  type        = string
  #default     = "develop"
}

# AKS Input Variables

# SSH Public Key for Linux VMs
variable "ssh_public_key" {
  #default = "~/.ssh/aks-prod-sshkeys-terraform/aksprodsshkey.pub"
  description = "This variable defines the SSH Public Key for Linux k8s Worker nodes"
  type        = string
  default     = ""
}

#################################
# AKS
#################################
variable "kubernetes_version" {
  type        = string
  default     = "1.30"
  description = "This variable defines the kubernetes version in AKS"
}

#################################
# DNS
#################################
# variable "dns_zone_id" {
#   type = string
#   description = "The ID of the DNS Zone"
# }

#################################
# testing (temporary)
#################################
variable "dns_parent_zone" {
  description = "DNS Parent Zone"
  type        = string
  default     = "enterprise.com" #"enterprise.com" # Don't change this
}
variable "dns_child_zone" {
  description = "DNS Child Zone"
  type        = string
  default     = "eng"
}

########################################
# AKS Networking (Non-Overlapping IPAM)
########################################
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

variable "availability_zones" {
  description = "Availability Zones for Multi-AZ AKS node pools"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "aks_sku_tier" {
  description = "AKS SKU tier ('Free', 'Standard', 'Premium'); auto-selects Standard in pro when empty"
  type        = string
  default     = ""
}

variable "aks_local_account_disabled" {
  description = "Disable Kubernetes local accounts in favor of Entra ID RBAC"
  type        = bool
  default     = true
}

variable "aks_network_data_plane" {
  description = "AKS network data plane ('cilium' or 'azure')"
  type        = string
  default     = "cilium"
}

variable "aks_network_policy" {
  description = "AKS network policy ('cilium', 'azure', or 'calico')"
  type        = string
  default     = "cilium"
}

variable "aks_network_plugin_mode" {
  description = "Set to 'overlay' for Azure CNI Overlay, or null for dynamic pod IP subnet mode"
  type        = string
  default     = null
}

variable "aks_pod_overlay_cidr" {
  description = "Overlay pod CIDR when aks_network_plugin_mode = 'overlay'"
  type        = string
  default     = "10.244.0.0/16"
}

variable "enable_aks_defender" {
  description = "Enable Microsoft Defender for Containers profile on AKS"
  type        = bool
  default     = false
}

variable "enable_hub_peering" {
  description = "Opt-in VNet Peering to Regional Hub VNet"
  type        = bool
  default     = false
}

variable "hub_vnet_id" {
  description = "Regional Hub VNet resource ID"
  type        = string
  default     = ""
}

variable "enable_forced_tunneling" {
  description = "Opt-in Forced Tunneling UDR via Hub Azure Firewall"
  type        = bool
  default     = false
}

variable "hub_firewall_private_ip" {
  description = "Hub Azure Firewall private IP next hop"
  type        = string
  default     = ""
}

variable "enable_diagnostic_settings" {
  description = "Attach Azure Monitor Diagnostic Settings to the AKS cluster control plane"
  type        = bool
  default     = true
}

variable "enable_amba_alerts" {
  description = "Provision Azure Monitor Baseline Alerts (AMBA) Action Group and metric alerts for AKS"
  type        = bool
  default     = true
}

variable "enable_finops_budgets" {
  description = "Provision FinOps resource group consumption budget alerts for AKS compute"
  type        = bool
  default     = true
}

variable "monthly_budget_amount" {
  description = "Monthly AKS Resource Group FinOps budget threshold in billing currency"
  type        = number
  default     = 2500
}

variable "budget_start_date" {
  description = "RFC3339 first-of-month start date for Azure Consumption Budget"
  default     = "2026-01-01T00:00:00Z"
  type        = string
}

variable "alert_emails" {
  description = "Recipient email addresses for AMBA AKS alerts and FinOps budget notifications"
  type        = list(string)
  default     = ["cloud-admin@example.com"]
}

variable "enable_resource_locks" {
  description = "Enable CanNotDelete lock on Production AKS Log Analytics Workspace"
  type        = bool
  default     = false
}