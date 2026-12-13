################################################################################
# CAF-2026 Enterprise-Scale Platform Governance Root Variables
################################################################################

variable "azure_subscription_management" {
  description = "Azure Subscription ID dedicated to Platform Management & Governance"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "azure_subscription_connectivity" {
  description = "Azure Subscription ID dedicated to Platform Connectivity Hub"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "azure_subscription_identity" {
  description = "Azure Subscription ID dedicated to Platform Identity & Entra ID Services"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "azure_subscription_landing_zone_eng" {
  description = "Azure Subscription ID for Engineering (Dev/QA/UAT/Pre) Landing Zone workloads"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "azure_subscription_landing_zone_pro" {
  description = "Azure Subscription ID for Production Landing Zone workloads"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "azure_subscription_landing_zone_ai" {
  description = "Azure Subscription ID for AI and Data Workload Landing Zone (CAF Dec 2026)"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "aad_tenant_id" {
  description = "Microsoft Entra ID Tenant ID used as default Management Group Tenant Root anchor"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "location" {
  description = "Primary Azure region for Management Group policy managed identities"
  type        = string
  default     = "northeurope"
}

variable "environment" {
  description = "Target governance environment tier ('eng' or 'pro')"
  type        = string
  default     = "eng"
  nullable    = false

  validation {
    condition     = contains(["eng", "pro"], var.environment)
    error_message = "The environment must be either 'eng' or 'pro'."
  }
}

variable "gitbranch" {
  description = "Source Git branch name ('develop' or 'main')"
  type        = string
  default     = "develop"
  nullable    = false

  validation {
    condition     = contains(["develop", "main"], var.gitbranch)
    error_message = "The gitbranch must be either 'develop' or 'main'."
  }
}

variable "Enterprise_product" {
  description = "Enterprise governance product identifier"
  type        = string
  default     = "platform-governance"
}

variable "mg_prefix" {
  description = "Short CAF Management Group naming prefix"
  type        = string
  default     = "caf"

  validation {
    condition     = can(regex("^[a-z0-9-]{2,10}$", var.mg_prefix))
    error_message = "mg_prefix must be 2 to 10 lowercase alphanumeric characters or hyphens."
  }
}

variable "parent_management_group_id" {
  description = "Optional parent Management Group ID; defaults to the Entra Tenant Root Group when empty"
  type        = string
  default     = ""
}

variable "allowed_locations" {
  description = "Azure Policy allowlisted regions aligned with data residency & multi-region Hub-Spoke"
  type        = list(string)
  default     = ["northeurope", "westeurope", "centralus", "eastus2"]
}

variable "enable_mg_policy_assignments" {
  description = "Feature Flag: Assign baseline CAF-2026 Azure Policy guardrails at Management Group scopes"
  type        = bool
  default     = true
}

variable "enable_subscription_associations" {
  description = "Feature Flag: Associate target subscriptions with Platform & Landing Zone Management Groups (false for dry-run offline PoC)"
  type        = bool
  default     = false
}
