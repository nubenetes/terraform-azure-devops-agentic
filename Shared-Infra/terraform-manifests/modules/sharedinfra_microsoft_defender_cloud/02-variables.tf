# Azure Location
variable "location" {
  type        = string
  description = "Azure Region where all these resources will be provisioned"
  default     = "northeurope"
}

#############
# RG Prefix
#############
variable "rg_prefix" {
  description = "The prefix which should be used for all rg resources"
  type        = string
  default     = "rg"
}

# Azure Environment Name
variable "environment" {
  type        = string
  description = "This variable defines the Environment"
  default     = "eng"
}

#################################
# Azure DevOps Git Branch Name
#################################
variable "gitbranch" {
  description = "This variable defines the git branch name on Azure DevOps Repo"
  type        = string
  default     = "develop"
}

#################################
# Enterprise Product: Shared Infra
#################################
variable "Enterprise_product" {
  type        = string
  description = "This variable defines the product"
  default     = "sharedinfra-mdc"
}

variable "defender_pricing_tier" {
  type        = string
  description = "Microsoft Defender for Cloud plan tier ('Free' or 'Standard'); defaults to Standard in pro and Free in eng when empty"
  default     = ""
}

variable "enable_finops_budgets" {
  type        = bool
  description = "Deploy FinOps subscription consumption budget alerts (80% actual, 100% actual, 110% forecasted)"
  default     = true
}

variable "monthly_budget_amount" {
  type        = number
  description = "Monthly subscription budget cap in billing currency for FinOps cost governance"
  default     = 5000
}

variable "budget_start_date" {
  type        = string
  description = "RFC3339 first-of-month start date for Azure Consumption Budget"
  default     = "2026-01-01T00:00:00Z"
}

variable "finops_alert_emails" {
  type        = list(string)
  description = "Recipient email addresses for AMBA platform alerts and FinOps budget notifications"
  default     = ["cloud-admin@example.com"]
}

variable "enable_amba_alerts" {
  type        = bool
  description = "Provision Azure Monitor Baseline Alerts (AMBA) platform Action Group"
  default     = true
}
