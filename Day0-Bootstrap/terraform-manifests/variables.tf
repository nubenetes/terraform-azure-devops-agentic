variable "azure_subscription_devops" {
  description = "Azure Subscription ID hosting the Day-0 Remote State Storage Account and OIDC Identities"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "location" {
  description = "Primary Azure region for Day-0 Terraform state storage and OIDC Managed Identities"
  type        = string
  default     = "northeurope"
}

variable "environment" {
  description = "Foundation environment tier ('eng' or 'pro')"
  type        = string
  default     = "pro"

  validation {
    condition     = contains(["eng", "pro"], var.environment)
    error_message = "environment must be either 'eng' or 'pro'."
  }
}

variable "gitbranch" {
  description = "Source Git branch ('develop' or 'main')"
  type        = string
  default     = "main"

  validation {
    condition     = contains(["develop", "main"], var.gitbranch)
    error_message = "gitbranch must be either 'develop' or 'main'."
  }
}

variable "tfstate_resource_group_name" {
  description = "Optional explicit Resource Group name for Day-0 state storage; auto-derived when empty"
  type        = string
  default     = ""
}

variable "tfstate_storage_account_name" {
  description = "Optional explicit Storage Account name (3-24 lowercase alphanumeric); auto-derived when empty"
  type        = string
  default     = ""
}

variable "tfstate_container_name" {
  description = "Private Blob Container storing isolated .tfstate files across all 7 CAF/WAF layers"
  type        = string
  default     = "citfstatefilespro"
}

variable "enable_storage_shared_key" {
  description = "Allow storage shared keys (false enforces pure Entra ID / OIDC RBAC authorization)"
  type        = bool
  default     = false
}

variable "enable_resource_locks" {
  description = "Attach CanNotDelete management lock on Production Remote State Storage Account"
  type        = bool
  default     = false
}

variable "azdo_organization_name" {
  description = "Azure DevOps organization slug for OIDC Workload Identity Federation subject binding"
  type        = string
  default     = "enterprise-org"
}

variable "azdo_organization_guid" {
  description = "Azure DevOps organization Entra GUID used in vstoken.dev.azure.com OIDC issuer URL"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "azdo_project_name" {
  description = "Azure DevOps project name owning the Terraform Service Connections"
  type        = string
  default     = "Enterprise-Cloud-Platform"
}

variable "azdo_service_connections" {
  description = "Map of Azure DevOps Service Connection names provisioned as OIDC Federated Identities"
  type        = map(string)
  default = {
    "svccon-sharedinfra-devops" = "Day-0 & Day-1 Remote State & DevOps Platform OIDC"
    "svccon-sharedinfra-dev"    = "Engineering Workloads & Hub-Spoke Dev/QA/UAT/Pre OIDC"
    "svccon-sharedinfra-pro"    = "Production Corp Landing Zone OIDC"
  }
}
