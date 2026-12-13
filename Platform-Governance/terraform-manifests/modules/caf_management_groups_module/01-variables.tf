variable "mg_prefix" {
  description = "Short CAF Management Group prefix"
  type        = string
}

variable "environment_suffix" {
  description = "Environment/branch suffix isolating develop vs main CAF hierarchies"
  type        = string
}

variable "location" {
  description = "Primary Azure region for Management Group policy assignments"
  type        = string
}

variable "parent_management_group_id" {
  description = "Parent Management Group resource ID anchoring the CAF intermediate root"
  type        = string
}

variable "allowed_locations" {
  description = "Allowlisted Azure regions enforced at the CAF intermediate root"
  type        = list(string)
}

variable "enable_mg_policy_assignments" {
  description = "Toggle Azure Policy assignments across Management Groups"
  type        = bool
  default     = true
}

variable "enable_subscription_associations" {
  description = "Toggle attaching subscriptions to Management Groups"
  type        = bool
  default     = false
}

variable "azure_subscription_management" {
  type = string
}

variable "azure_subscription_connectivity" {
  type = string
}

variable "azure_subscription_identity" {
  type = string
}

variable "azure_subscription_landing_zone_eng" {
  type = string
}

variable "azure_subscription_landing_zone_pro" {
  type = string
}

variable "azure_subscription_landing_zone_ai" {
  description = "Azure Subscription ID for AI and Data Workload Landing Zone"
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}
