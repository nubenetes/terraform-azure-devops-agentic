variable "location" {
  description = "Azure Region for the Regional Hub Virtual Network"
  type        = string
}

variable "location_code" {
  description = "Short region code ('ne', 'cus')"
  type        = string
}

variable "rg_prefix" {
  description = "Resource group prefix"
  type        = string
  default     = "rg"
}

variable "environment" {
  description = "Environment tier ('eng' or 'pro')"
  type        = string
}

variable "gitbranch" {
  description = "Git branch ('develop' or 'main')"
  type        = string
}

variable "Enterprise_product" {
  description = "Product identifier"
  type        = string
  default     = "sharedinfra-hub"
}

variable "hub_vnet_cidr" {
  description = "Non-overlapping Hub VNet CIDR block"
  type        = string
  default     = "10.100.0.0/22"
}

variable "availability_zones" {
  description = "Availability Zones for zone-redundant Hub resources"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "enable_nat_gateway" {
  description = "Enable Hub NAT Gateway for deterministic shared-services outbound egress"
  type        = bool
  default     = true
}

variable "enable_azure_firewall" {
  description = "Opt-in Azure Firewall & Firewall Policy for Zero-Trust Hub inspection"
  type        = bool
  default     = false
}

variable "firewall_sku_tier" {
  description = "Azure Firewall SKU tier ('Standard' or 'Premium')"
  type        = string
  default     = "Standard"
}

variable "enable_private_dns_zones" {
  description = "Provision centralized CAF Azure Private DNS Zones linked to the Hub VNet"
  type        = bool
  default     = true
}

variable "private_dns_zone_names" {
  description = "Centralized Azure Private Link DNS zone names hosted in the Regional Hub"
  type        = list(string)
  default = [
    "privatelink.vaultcore.azure.net",
    "privatelink.blob.core.windows.net",
    "privatelink.file.core.windows.net",
    "privatelink.azurewebsites.net",
    "privatelink.documents.azure.com",
    "privatelink.azurecr.io",
  ]
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID for Hub Firewall Diagnostic Settings"
  type        = string
  default     = ""
}

variable "enable_diagnostic_settings" {
  description = "Attach Azure Monitor Diagnostic Settings to Hub networking control plane resources"
  type        = bool
  default     = true
}

variable "enable_resource_locks" {
  description = "Enable CanNotDelete management locks on Production Hub VNets (opt-in for CI teardown compatibility)"
  type        = bool
  default     = false
}
