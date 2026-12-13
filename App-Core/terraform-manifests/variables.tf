
################################################################
# Azure Subscription
# https://learn.microsoft.com/en-us/azure/active-directory/fundamentals/active-directory-how-subscriptions-associated-directory
#################################################################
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
variable "rg_prefix" {
  description = "The prefix which should be used for all rg resources"
  type        = string
  default     = "rg"
}
#################################
# Azure Environment Name
#################################
variable "environment" {
  description = "This variable defines the Environment"
  type        = string
  default     = "dev"
  validation {
    condition     = contains(["dev", "qa", "uat", "pre", "pro", "dem", "res"], var.environment)
    error_message = "Environment must be one of: dev, qa, uat, pre, pro, dem, res."
  }
}

#################################
# Azure DevOps Git Branch Name
#################################
variable "gitbranch" {
  description = "This variable defines the git branch name on Azure DevOps Repo"
  type        = string
  default     = "develop"
  validation {
    condition     = contains(["develop", "main"], var.gitbranch)
    error_message = "gitbranch must be either 'develop' or 'main'."
  }
}

###################
# AAD Tenant ID
###################
variable "aad_tenant_id" {
  description = "This variable defines AAD Tenant ID"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

#############
# Azure VNet
#############
variable "vnet_cidr" {
  description = "VNet CIDR"
  type        = string
  default     = "10.10.0.0/24"
}

# % sipcalc 10.10.0.0/24 -s 26
# -[ipv4 : 10.10.0.0/24] - 0
#
# [Split network]
# Network			- 10.10.0.0      - 10.10.0.63
# Network			- 10.10.0.64     - 10.10.0.127
# Network			- 10.10.0.128    - 10.10.0.191
# Network			- 10.10.0.192    - 10.10.0.255
variable "subnet_cidr" {
  description = "Subnet CIDR"
  type        = string
  default     = "10.10.0.0/26"
}
# variable "subnet_cidr_2" {
#   description = "Subnet CIDR 2"
#   type = string
#   default = "10.10.0.64/26"
# }

#######################
# DNS
#######################
variable "dns_parent_zone" {
  description = "DNS Parent Zone"
  type        = string
  default     = "enterprise.com" # Don't change this
}
variable "dns_child_zone" {
  description = "DNS Child Zone"
  type        = string
  default     = "eng"
}
variable "dns_prefix" {
  description = "A prefix for App-Core portal dns based resources"
  type        = string
  default     = "appc" #  #Alternatives: app, appc, appcore, core, etc
  # azurerm_linux_web_app.appcore_back_api -> obtains key-vault-client name from "kv-<AETITLE>-<APP_ENVIRONMENT>" with:
  #     APP_ENVIRONMENT  = local.appcore_dns_name
  #     appcore_dns_name  = "${var.dns_prefix}${local.gitbranch}${var.location_code}${local.env_generator}"
}
variable "dns_prefix_viewer" {
  description = "A prefix for app-analysis-viewer dns based resources"
  type        = string
  default     = "appp"
}
variable "dns_location_code_europe" {
  description = "Azure Region Code - Short name of location var"
  type        = string
  default     = "ne"
}
variable "dns_location_code_unitedstates" {
  description = "Azure Region Code - Short name of location var"
  type        = string
  default     = "cus"
}

#################################
# Enterprise Product: App-Core
#################################
variable "Enterprise_product" {
  description = "This variable defines the product"
  type        = string
  default     = "appcore" # Alternatives: app, appcore, core, etc
}
variable "Enterprise_product_k8s_prefix" {
  description = "This variable defines the product"
  type        = string
  default     = "appc"
}

#################################
# Enterprise Product: app-analysis
#################################
variable "app-analysis-service_name" {
  description = "This variable defines the product"
  type        = string
  default     = "app-analysis" # Alternatives: app-analysis, app-analysis, analysis, etc
}

#################################
# Enterprise Product: App-Link Cloud
#################################
variable "app_link_cloud_name" {
  description = "name of applink-cloud"
  type        = string
  default     = "applink-cloud" # Alternatives: applinkcloud, applink-cloud, etc
}

##########################################################
# Service Principal used by Azure DevOps App-Link pipeline
##########################################################
variable "sp_app_link_object_id" {
  description = "Service Principal (Enterprise Application object_id) used by Azure DevOps App-Link pipeline"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000" # sp-App-Link-Enterprise-dev
}

#################################
# Azure Storage Account
#################################
variable "storage_prefix" {
  description = "The prefix which should be used for all storage resources"
  type        = string
  default     = "stappcore"
}
variable "storage_account_tier" {
  description = "storage account tier"
  type        = string
  default     = "Standard"
}
variable "storage_account_replication_type" {
  description = "storage account replication type"
  type        = string
  default     = "LRS" #"RAGRS"
}
# variable "storage_account_kind" {
#   description = "storage account kind"
#   type = string
#   default =  "StorageV2"  #"FileStorage"
# }

##################
# Secrets
##################
variable "secret_appGatewayListenerSecure" {
  description = "content of certificate.pfx file to be imported into appcore's app gateway"
  sensitive   = true
}
# variable "secret_certificate_passphrase" {
#   description = "passphrase of certificate.pfx file to be imported into appcore's app gateway"
#   sensitive   = true
# }
variable "secret_docker_registry_server_password" {
  description = "DOCKER_REGISTRY_SERVER_PASSWORD in 11-app-service.tf"
  sensitive   = true
}
variable "secret_applink_azure_devops_endpoint_pat" {
  description = "A service user Personal Access Token required to trigger App-Link Azure DevOps pipeline - applink_DOWNLOAD_KEY in 11-app-service.tf"
  sensitive   = true
}

####################
# App Gateway
####################
variable "frontend_ip_configuration_name" {
  default = "appGwIPconf"
}
variable "gateway_ip_configuration_name" {
  default = "gatewayIpConf"
}

####################
# App Service
####################

# variable "plan_tier" {
#   type        = string
#   description = "The tier of app service plan to create"
#   default     = "Standard"
# }
variable "plan_sku" {
  description = "The sku of app service plan to create (Premium v3 2026 standard)"
  type        = string
  default     = "P2v3" # Upgraded from P2v2 for WAF 2026 Cost/Performance Efficiency
}

variable "docker_enable_ci" {
  description = "DOCKER_ENABLE_CI in App Service"
  type        = string
  default     = true
}

#################################################################################################
# List of Clients
# https://blog.gruntwork.io/terraform-tips-tricks-loops-if-statements-and-gotchas-f739bbae55f9
#################################################################################################
variable "client_names_europe" {
  description = "Create Azure resources with these client names"
  type        = list(any)
  default     = ["client1"]
  validation {
    condition     = alltrue([for c in var.client_names_europe : length(c) <= 12 && can(regex("^[a-z0-9-]+$", lower(c)))])
    error_message = "Each client name must be at most 12 characters and contain only alphanumeric characters and hyphens."
  }
}
variable "client_names_unitedstates" {
  description = "Create Azure resources with these client names"
  type        = list(any)
  default     = ["client1"]
  validation {
    condition     = alltrue([for c in var.client_names_unitedstates : length(c) <= 12 && can(regex("^[a-z0-9-]+$", lower(c)))])
    error_message = "Each client name must be at most 12 characters and contain only alphanumeric characters and hyphens."
  }
}


#################################################################################################
# Test Users
#################################################################################################
variable "testuser1" {
  description = "Create test user without admin permissions"
  type        = string
  default     = "testuser1"
}
variable "testadmin" {
  description = "Create test user with admin permissions"
  type        = string
  default     = "testadmin"
}

################################################################################################
# MONGODB ATLAS
################################################################################################
variable "oplog_size_mb" {
  description = "(Optional) The custom oplog size of the cluster. Without a value that indicates that the cluster users the default oplog size calculated by Atlas"
  type        = number
  default     = null
  # A value that represents absence or omission. If you set an argument of a resource to null, Terraform behaves as though you had completely omitted it — it will use
  # the argument's default value if it has one, or raise an error if the argument is mandatory. null is most useful in conditional expressions, so you can dynamically omit an argument if a condition isn't met.
  # Examples: 990 3090 4672
  # You can't set the oplog to less than 990 megabytes. https://www.mongodb.com/docs/atlas/cluster-additional-settings/
}
variable "secret_mongodb_atlas_public_key" {
  description = "Public Programmatic API key to authenticate to Atlas"
  type        = string
  sensitive   = true
}
variable "secret_mongodb_atlas_private_key" {
  description = "Private Programmatic API key to authenticate to Atlas"
  type        = string
  sensitive   = true
}
variable "mongodb_atlas_org_id" {
  description = "MongoDB Organization ID"
  type        = string
  default     = "000000000000000000000000" # EnterpriseDEVTEST
  sensitive   = false
}
variable "mongodb_atlas_cloud_provider" {
  description = "The cloud provider to use, must be AWS, GCP or AZURE"
  type        = string
  default     = "AZURE"
}
variable "mongodb_atlas_europe_region" {
  # https://www.mongodb.com/docs/atlas/reference/microsoft-azure/#microsoft-azure
  description = "MongoDB Atlas Cluster Region, must be a region for the provider given"
  type        = string
  default     = "EUROPE_NORTH"
  #default     = "EUROPE_WEST"
}
variable "mongodb_atlas_unitedstates_region" {
  # https://www.mongodb.com/docs/atlas/reference/microsoft-azure/#microsoft-azure
  description = "MongoDB Atlas Cluster Region, must be a region for the provider given"
  type        = string
  default     = "US_CENTRAL"
}
variable "mongodb_atlas_mongodbversion" {
  description = "The Major MongoDB Version"
  type        = string
  default     = "7.0"
}
variable "mongodb_atlas_dbadmin" {
  description = "MongoDB Atlas Database Admin User Name"
  type        = string
  default     = "Enterpriseadmin"
  sensitive   = false
}
variable "secret_mongodb_atlas_dbadmin_password" {
  description = "MongoDB Atlas Database Admin Password"
  type        = string
  sensitive   = true
}
variable "mongodb_atlas_dbuser" {
  description = "MongoDB Atlas Database User Name"
  type        = string
  default     = "Enterpriseuser"
  sensitive   = false
}
variable "secret_mongodb_atlas_dbuser_password" {
  description = "MongoDB Atlas Database User Password"
  type        = string
  sensitive   = true
}
variable "mongodb_atlas_database_name" {
  description = "The database in the cluster to limit the database user to, the database does not have to exist yet"
  type        = string
  default     = "core"
}
variable "mongodb_atlas_cidr_block" {
  description = "The cidr range that the cluster will be accessed from"
  type        = string
  default     = "0.0.0.0/0" # any address is allowed
}
# variable "mongodb_atlas_ip_address" {
#   description = "The IP address that the cluster will be accessed from, can also be a CIDR range or AWS security group"
#   type        = string
#   default     =             # "0.0.0.0" is not valid
# }


#######################
# app Link
#######################
variable "applink_onprem_azure_devops_pipeline_endpoint" {
  type = string
}

#################################
# Docker
#################################
variable "docker_registry" {
  description = "Docker Registry Server URL"
  type        = string
  default     = "https://enterpriseappcr.azurecr.io"
}
variable "docker_registry_username" {
  description = "Docker Registry Username"
  type        = string
  default     = "enterpriseappcr"
  sensitive   = true
}

##################################
# Docker Images 1/2 - MAIN BRANCH
# App Service - Enterprise App-Core:
##################################
variable "app_docker_image_appcore_front_spa" {
  description = "App-Core Portal Frontend Docker Image"
  type        = string
  default     = "enterpriseappcr.azurecr.io/enterprise_engine"
}
variable "app_docker_image_tag_appcore_front_spa" {
  description = "App-Core Portal Frontend Image Tag"
  type        = string
  default     = "1.8.0"
}
variable "app_docker_image_appcore_back_api" {
  description = "App-Core Portal Backend Docker Image"
  type        = string
  default     = "enterpriseappcr.azurecr.io/enterprise_engine_backend"
}
variable "app_docker_image_tag_appcore_back_api" {
  description = "App-Core Portal Backend Image Tag"
  type        = string
  default     = "1.8.0"
}
variable "app_docker_image_applink_cloud_api" {
  description = "App-Core App-Link Cloud Docker Image"
  type        = string
  default     = "enterpriseappcr.azurecr.io/applink_cloud"
}
variable "app_docker_image_tag_applink_cloud_api" {
  description = "App-Core App-Link Cloud Docker Image Tag"
  type        = string
  default     = "1.2.0"
}
variable "app_docker_image_pdf_renderer" {
  description = "App-Core PDF Renderer Docker Image"
  type        = string
  default     = "enterpriseappcr.azurecr.io/pdf_renderer"
}
variable "app_docker_image_tag_pdf_renderer" {
  description = "App-Core PDF Renderer Docker Image Tag"
  type        = string
  default     = "1.1.0"
}
variable "app_docker_image_analysis_viewer_frontend" {
  description = "App-Core analysis Viewer Frontend Docker Image"
  type        = string
  default     = "enterpriseappcr.azurecr.io/pipeline_viewer"
}
variable "app_docker_image_tag_analysis_viewer_frontend" {
  description = "App-Core analysis Viewer Frontend Docker Image Tag"
  type        = string
  default     = "1.7.4"
}
variable "secret_applink_cloud_email_apikey" {
  description = "applink_cloud_email_apikey"
  type        = string
  sensitive   = true
  default     = "value"
}

variable "secret_azure_devops_sp" {
  description = "client_secret of the Service Principal that run this Azure DevOps Pipeline. Required by kubelogin in terraform kubernetes provider"
  type        = string
  sensitive   = true
  default     = "value"
}

##################################################
# Docker Images 1/2 - MAIN BRANCH
# App Service - analysis viewer backend (client):
##################################################
variable "app_docker_image_analysis_viewer_backend" {
  description = "App-Core analysis Viewer Backend Docker Image"
  type        = string
  default     = "enterpriseappcr.azurecr.io/pipeline_viewer_backend"
}
variable "app_docker_image_tag_analysis_viewer_backend" {
  description = "App-Core analysis Viewer Backend Docker Image Tag"
  type        = string
  default     = "1.7.5"
}

######################################
# Docker Images 2/2 - DEVELOP BRANCH
# App Service - Enterprise App-Core:
######################################
# variable "app_docker_image_appcore_front_spaDevelopBranch" {
#   description = "App-Core Portal Frontend Docker Image"
#   type        = string
#   default     = "enterpriseappcr.azurecr.io/enterprise_engine"
# }
# variable "app_docker_image_tag_appcore_front_spaDevelopBranch" {
#   description = "App-Core Portal Frontend Image Tag"
#   type        = string
#   default     = "1.8.0"
# }
# variable "app_docker_image_appcore_back_apiDevelopBranch" {
#   description = "App-Core Portal Backend Docker Image"
#   type        = string
#   default     = "enterpriseappcr.azurecr.io/enterprise_engine_backend"
# }
# variable "app_docker_image_tag_appcore_back_apiDevelopBranch" {
#   description = "App-Core Portal Backend Image Tag"
#   type        = string
#   default     = "1.8.0"
# }
# variable "app_docker_image_applink_cloud_apiDevelopBranch" {
#   description = "App-Core App-Link Cloud Docker Image"
#   type        = string
#   default     = "enterpriseappcr.azurecr.io/applink_cloud"
# }
# variable "app_docker_image_tag_applink_cloud_apiDevelopBranch" {
#   description = "App-Core App-Link Cloud Docker Image Tag"
#   type        = string
#   default     = "1.2.0"
# }
# variable "app_docker_image_pdf_rendererDevelopBranch" {
#   description = "App-Core PDF Renderer Docker Image"
#   type        = string
#   default     = "enterpriseappcr.azurecr.io/pdf_renderer"
# }
# variable "app_docker_image_tag_pdf_rendererDevelopBranch" {
#   description = "App-Core PDF Renderer Docker Image Tag"
#   type        = string
#   default     = "1.1.0"
# }
# variable "app_docker_image_analysis_viewer_frontendDevelopBranch" {
#   description = "App-Core analysis Viewer Frontend Docker Image"
#   type        = string
#   default     = "enterpriseappcr.azurecr.io/pipeline_viewer"
# }
# variable "app_docker_image_tag_analysis_viewer_frontendDevelopBranch" {
#   description = "App-Core analysis Viewer Frontend Docker Image Tag"
#   type        = string
#   default     = "1.7.4"
# }
##################################################
# Docker Images 2/2 - DEVELOP BRANCH
# App Service - analysis viewer backend (client):
##################################################
# variable "app_docker_image_analysis_viewer_backendDevelopBranch" {
#   description = "App-Core analysis Viewer Backend Docker Image"
#   type        = string
#   default     = "enterpriseappcr.azurecr.io/pipeline_viewer_backend"
# }
# variable "app_docker_image_tag_analysis_viewer_backendDevelopBranch" {
#   description = "App-Core analysis Viewer Backend Docker Image Tag"
#   type        = string
#   default     = "1.7.5"
# }

################################
# AKS Computation - Kubernetes
################################
variable "aks_computation_azure_subscription_id" {
  description = "Azure Subscription ID with AKS Computation"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000" # "Enterprise Example-Dev-Subscription"
}
variable "k8s_cluster_name" {
  description = "Kubernetes Cluster Name"
  type        = string
  default     = "aks-neeng" #"aks-computation-devtest" # "aks-computation-core"
}
variable "k8s_resource_group" {
  description = "Azure RG with AKS"
  type        = string
  default     = "rg-sharedinfra-aks-neeng" #"rg-aks-computation-devtest"
  sensitive   = true
}
variable "k8s_namespace" {
  description = "k8s namespace with AKS Computation"
  type        = string
  default     = "Enterprise"
  sensitive   = true
}

variable "secret_aks_kube_config_host_europe" {
  description = "aks_kube_config_host"
  type        = string
  sensitive   = true
  default     = "rg-sharedinfra-aks-neeng-b360a135.hcp.northeurope.azmk8s.io:443"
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
  default     = "rg-sharedinfra-aks-neeng-16e7a689.hcp.northeurope.azmk8s.io:443"
}

variable "secret_aks_kube_config_cluster_ca_certificate_unitedstates" {
  description = "aks_kube_config_cluster_ca_certificate"
  type        = string
  sensitive   = true
  default     = "value"
}


#########################################################################################################################
# Key Vault & CAF/WAF 2026 Compliance Settings
#########################################################################################################################
variable "vault_purge_protection_enabled" {
  description = "Enable Key Vault purge protection in non-prod environments (automatically forced true when environment == 'pro')"
  type        = bool
  default     = false
}

variable "vault_soft_delete_retention_days" {
  description = "Number of days soft-deleted Key Vault items are retained (7 to 90 days; WAF 2026 standard: 90)"
  type        = number
  default     = 90

  validation {
    condition     = var.vault_soft_delete_retention_days >= 7 && var.vault_soft_delete_retention_days <= 90
    error_message = "vault_soft_delete_retention_days must be between 7 and 90."
  }
}

variable "purge_soft_delete_on_destroy" {
  description = "Allow Terraform provider to purge soft-deleted Key Vaults on destroy (false recommended by WAF 2026)"
  type        = bool
  default     = false
}

variable "enable_client_keyvault_rbac" {
  description = "When true, switch client Key Vaults from Compound Identity Access Policies to pure Azure RBAC"
  type        = bool
  default     = false
}

variable "availability_zones" {
  description = "Availability Zones for Application Gateway v2, Public IPs, and Zone-Balanced plans"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "waf_policy_mode" {
  description = "WAF v2 Policy enforcement mode ('Detection' or 'Prevention')"
  type        = string
  default     = "Prevention"

  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_policy_mode)
    error_message = "waf_policy_mode must be 'Detection' or 'Prevention'."
  }
}

variable "waf_drs_version" {
  description = "Microsoft_DefaultRuleSet version for Application Gateway WAF v2 Policy"
  type        = string
  default     = "2.1"
}

variable "waf_bot_manager_version" {
  description = "Microsoft_BotManagerRuleSet version for Application Gateway WAF v2 Policy"
  type        = string
  default     = "1.0"
}

variable "private_endpoints_subnet_cidr" {
  description = "Non-overlapping /27 subnet CIDR inside vnet_cidr reserved for Azure Private Endpoints"
  type        = string
  default     = "10.10.0.64/27"
}

variable "webapps_vnet_integration_subnet_cidr" {
  description = "Non-overlapping /27 subnet CIDR inside vnet_cidr delegated to Microsoft.Web/serverFarms"
  type        = string
  default     = "10.10.0.96/27"
}

variable "enable_hub_peering" {
  description = "Opt-in VNet Peering from App-Core Spoke VNet to Regional Hub VNet"
  type        = bool
  default     = false
}

variable "hub_vnet_id_europe" {
  description = "Resource ID of North Europe Hub VNet for App-Core peering"
  type        = string
  default     = ""
}

variable "hub_vnet_id_us" {
  description = "Resource ID of Central US Hub VNet for App-Core peering"
  type        = string
  default     = ""
}

variable "enable_private_endpoints" {
  description = "Opt-in Azure Private Endpoints & Private Link lockdown for Key Vaults, Storage, and Web Apps"
  type        = bool
  default     = false
}

variable "private_dns_zone_ids_europe" {
  description = "Map of Hub Private DNS Zone IDs in North Europe (keys: vault, blob, file, sites)"
  type        = map(string)
  default     = {}
}

variable "private_dns_zone_ids_us" {
  description = "Map of Hub Private DNS Zone IDs in Central US (keys: vault, blob, file, sites)"
  type        = map(string)
  default     = {}
}

variable "enable_vnet_integration" {
  description = "Integrate Linux Web Apps outbound traffic with the delegated App-Core VNet subnet"
  type        = bool
  default     = true
}

variable "storage_blob_versioning_enabled" {
  description = "Enable Azure Blob Storage versioning and change feed"
  type        = bool
  default     = true
}

variable "storage_soft_delete_days" {
  description = "Soft delete retention days for Storage Blobs and Containers"
  type        = number
  default     = 14
}

variable "storage_shared_access_key_enabled" {
  description = "Allow Storage Shared Access Key access (set false when migrating fully to Entra ID OAuth)"
  type        = bool
  default     = true
}

variable "storage_public_network_access_enabled" {
  description = "Allow public network access on Storage Account when Private Endpoints are disabled"
  type        = bool
  default     = true
}

variable "enable_app_service_zone_balancing" {
  description = "Enable Multi-AZ zone redundancy on App Service Plan when environment == 'pro'"
  type        = bool
  default     = false
}

#################################################
# Key Vault Access Policy (1 per client)
# Compound Identity - Security Principal Group
# 15-key-vault-clients.tf
#################################################
# variable "vault_access_policy_compound_identity_security_principal_group" {
#   description = "Compound Identity Security Principal Group"
#   type        = string
#   default     = "00000000-0000-0000-0000-000000000000" # AAD_Developers Security Principal Group (object_id)
# }

########################################
# compound_identity_appcore_back_api_app_role_admin
########################################
variable "vault_access_policy_compound_identity_appcore_back_api_app_role_admin_key_permissions" {
  description = "Compound Identity Vault Access Policy Key Permissions"
  type        = list(string)
  default = [
    "Get",
    "Create",
    "List",
    "Delete",
    "Update",
  ]
}

variable "vault_access_policy_compound_identity_appcore_back_api_app_role_admin_secret_permissions" {
  description = "Compound Identity Vault Access Policy Secret Permissions"
  type        = list(string)
  default = [
    "Get",
    "Set",
    "List",
    "Delete",
    "Recover",
    "Purge",
    "Restore",
  ]
}

variable "vault_access_policy_compound_identity_appcore_back_api_app_role_admin_certificate_permissions" {
  description = "Compound Identity Vault Access Policy Certificate Permissions"
  type        = list(string)
  default = [
    "Get",
    "Create",
    "List",
    "Delete",
    "GetIssuers",
    "DeleteIssuers",
    "Recover",
    "Restore",
    "Purge",
    "Update",
    "Import",
  ]
}

########################################
# compound_identity_appcore_back_api_app_role_viewer
########################################
variable "vault_access_policy_compound_identity_appcore_back_api_app_role_viewer_key_permissions" {
  description = "Compound Identity Vault Access Policy Key Permissions"
  type        = list(string)
  default = [
    "Get",
    "List",
  ]
}

variable "vault_access_policy_compound_identity_appcore_back_api_app_role_viewer_secret_permissions" {
  description = "Compound Identity Vault Access Policy Secret Permissions"
  type        = list(string)
  default = [
    "Get",
    "List",
    "Set",
  ]
}

variable "vault_access_policy_compound_identity_appcore_back_api_app_role_viewer_certificate_permissions" {
  description = "Compound Identity Vault Access Policy Certificate Permissions"
  type        = list(string)
  default = [
    "Get",
    "List",
    "GetIssuers",
  ]
}

########################################
# AAD DEVELOPERS GROUP principal_id
########################################
variable "aad_developers_group" {
  description = "Azure AD Group principal_id with developers that require access to a deployed RG"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000" # AAD_azure_devops_developers
}
variable "aad_developers_group_assigned_role" {
  description = "Built-in role assigned to AAD Developers Group"
  type        = string
  default     = "Reader" # Built-in role: View all resources, but does not allow you to make any changes.
}

variable "aad_developers_group_storage_blob_assigned_role" {
  description = "Built-in storage blob role assigned to AAD Developers Group"
  type        = string
  default     = "Storage Blob Data Reader" # Built-in role: Allows for read access to Azure Storage blob containers and data.
}


#################################################
# AAD DEVELOPERS GROUP - RBAC
#################################################

variable "vault_rbac_aad_developers_group_permissions" {
  description = "Built-in Key Vault role assigned to AAD Developers Group"
  type        = string
  default     = "Key Vault Reader" # Built-in role
}

#################################################
# AAD DEVELOPERS GROUP - Key Vault Access Policy
#################################################
variable "vault_access_policy_aad_developers_group_key_permissions" {
  description = "Compound Identity Vault Access Policy Key Permissions"
  type        = list(string)
  default = [
    "Get",
    "List",
  ]
}

variable "vault_access_policy_aad_developers_group_secret_permissions" {
  description = "Compound Identity Vault Access Policy Secret Permissions"
  type        = list(string)
  default = [
    "Get",
    "List",
  ]
}

variable "vault_access_policy_aad_developers_group_certificate_permissions" {
  description = "Compound Identity Vault Access Policy Certificate Permissions"
  type        = list(string)
  default = [
    "Get",
    "List",
    "GetIssuers",
  ]
}



########################################
# AAD_Administrators Security Group
########################################
variable "aad_administrators_group" {
  description = "AAD_Administrators Security Group"
  type        = string
  #default     = "00000000-0000-0000-0000-000000000000"  # AAD_Administrators Security Group
  default = "00000000-0000-0000-0000-000000000000" # AAD_azure_devops_admins Security Group
}

########################################
# New analysis Viewer with 6 views
########################################
variable "new_analysis_viewer_with_six_views" {
  description = "Enable new analysis viewer with 6 views"
  type        = string
  default     = "false"
}

########################################
# Azure Backup Policy
########################################

variable "backup_policy_retention_daily" {
  description = "Azure Backup Policy Retention Daily"
  type        = number
  default     = 7
}

variable "backup_policy_retention_weekly" {
  description = "Azure Backup Policy Retention Weekly"
  type        = number
  default     = 4
}

variable "backup_policy_retention_monthly" {
  description = "Azure Backup Policy Retention Monthly"
  type        = number
  default     = 0
}

# variable "backup_policy_retention_yearly" {
#   description = "Azure Backup Policy Retention Yearly"
#   type        = number
#   default     = 1
# }

variable "enable_diagnostic_settings" {
  description = "Route App-Core App Gateway, Key Vaults, and Web API diagnostics to Log Analytics"
  type        = bool
  default     = true
}

variable "enable_amba_alerts" {
  description = "Provision Azure Monitor Baseline Alerts (AMBA) for App Gateway, API 5xx, and CPU"
  type        = bool
  default     = true
}

variable "enable_finops_budgets" {
  description = "Provision FinOps consumption budget alerts on the App-Core Resource Group"
  type        = bool
  default     = true
}

variable "monthly_budget_amount" {
  description = "Monthly App-Core Resource Group FinOps budget threshold in billing currency"
  type        = number
  default     = 3000
}

variable "enable_service_plan_autoscale" {
  description = "Enable Azure Monitor autoscale for App-Core Service Plan capacity resilience"
  type        = bool
  default     = true
}

variable "service_plan_max_workers" {
  description = "Maximum App Service Plan worker instances under autoscale"
  type        = number
  default     = 10
}

variable "agw_min_capacity" {
  description = "Minimum Application Gateway v2 instances (-1 auto-selects 2 in pro and 0 in eng)"
  type        = number
  default     = -1
}

variable "agw_max_capacity" {
  description = "Maximum Application Gateway v2 instances under autoscale"
  type        = number
  default     = 10
}

variable "enable_resource_locks" {
  description = "Enable CanNotDelete locks on Production Key Vaults and Storage Accounts"
  type        = bool
  default     = false
}
