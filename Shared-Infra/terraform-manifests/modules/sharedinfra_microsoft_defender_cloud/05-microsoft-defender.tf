##########################################################################################################################################
# Microsoft Defender
# https://techcommunity.microsoft.com/t5/microsoft-defender-for-cloud/deploy-microsoft-defender-for-cloud-via-terraform/ba-p/3563710
##########################################################################################################################################

####################################################################
# Enabling the default Azure Security Benchmark Policy initiative
####################################################################

data "azurerm_policy_set_definition" "cis_benchmark" {
  display_name = "Microsoft cloud security benchmark"
}

resource "azurerm_subscription_policy_assignment" "asb_assignment" {
  name                 = "azuresecuritybenchmark"
  display_name         = "Azure Security Benchmark"
  policy_definition_id = data.azurerm_policy_set_definition.cis_benchmark.id
  subscription_id      = data.azurerm_subscription.current.id
}

#########################
# Enabling MDC Plans
#########################

resource "azurerm_security_center_subscription_pricing" "mdc_arm" {
  tier          = local.effective_defender_tier
  resource_type = "Arm"
  subplan       = local.effective_defender_tier == "Standard" ? "PerApiCall" : null
}

resource "azurerm_security_center_subscription_pricing" "mdc_appservices" {
  tier          = local.effective_defender_tier
  resource_type = "AppServices"
}

removed {
  from = azurerm_security_center_subscription_pricing.mdc_containerregistry
  lifecycle {
    destroy = false
  }
}

resource "azurerm_security_center_subscription_pricing" "mdc_keyvaults" {
  tier          = local.effective_defender_tier
  resource_type = "KeyVaults"
  subplan       = local.effective_defender_tier == "Standard" ? "PerKeyVault" : null
}

resource "azurerm_security_center_subscription_pricing" "mdc_storageaccounts" {
  tier          = local.effective_defender_tier
  resource_type = "StorageAccounts"
  subplan       = local.effective_defender_tier == "Standard" ? "DefenderForStorageV2" : null
}

resource "azurerm_security_center_subscription_pricing" "mdc_containers" {
  tier          = local.effective_defender_tier
  resource_type = "Containers"
}

############################################
# Enabling integrations with MDE and MDCA
############################################

resource "azurerm_security_center_setting" "setting_mcas" {
  setting_name = "MCAS"
  enabled      = false
}

resource "azurerm_security_center_setting" "setting_mde" {
  setting_name = "WDATP"
  enabled      = true
}

################################
# Setting up security contacts
################################

resource "azurerm_security_center_contact" "mdc_contact" {
  name                = "default"
  email               = "cloud-admin@example.com"
  phone               = "+10000000000"
  alert_notifications = true
  alerts_to_admins    = true
}

###################################################
# Enabling Log Analytics agent auto-provisioning
###################################################

removed {
  from = azurerm_security_center_auto_provisioning.auto-provisioning
  lifecycle {
    destroy = false
  }
}


#########################################################
# Enabling Vulnerability Assessment auto-provisioning
#########################################################

resource "azurerm_subscription_policy_assignment" "va-auto-provisioning" {
  name                 = "mdc-va-autoprovisioning"
  display_name         = "Configure machines to receive a vulnerability assessment provider"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/13ce0167-8ca6-4048-8e6b-f996402e3c1b"
  subscription_id      = data.azurerm_subscription.current.id
  identity {
    type = "SystemAssigned"
  }
  #location = "North Europe"
  location   = azurerm_resource_group.sharedinfra_mdc_rg.location
  parameters = <<PARAMS
{ "vaType": { "value": "mdeTvm" } }
PARAMS
}

resource "azurerm_role_assignment" "va-auto-provisioning-identity-role" {
  scope                = data.azurerm_subscription.current.id
  role_definition_name = "Security Admin"
  principal_id         = azurerm_subscription_policy_assignment.va-auto-provisioning.identity[0].principal_id
}


############################################################
# create the Log Analytics workspace together with MDC
############################################################

resource "azurerm_log_analytics_workspace" "la_workspace" {
  name                = "mdc-security-workspace-${local.environment}"
  location            = azurerm_resource_group.sharedinfra_mdc_rg.location
  resource_group_name = azurerm_resource_group.sharedinfra_mdc_rg.name
  sku                 = "PerGB2018"
  tags                = local.tags
}

resource "azurerm_security_center_workspace" "la_workspace" {
  scope        = data.azurerm_subscription.current.id
  workspace_id = azurerm_log_analytics_workspace.la_workspace.id
}

# ###########################################
# # Configuring Continuous Export settings
# ###########################################

resource "azurerm_security_center_automation" "la-exports" {
  name                = "ExportToWorkspace"
  location            = azurerm_resource_group.sharedinfra_mdc_rg.location
  resource_group_name = azurerm_resource_group.sharedinfra_mdc_rg.name
  tags                = local.tags

  action {
    type        = "loganalytics"
    resource_id = azurerm_log_analytics_workspace.la_workspace.id
  }

  source {
    event_source = "Alerts"
    rule_set {
      rule {
        property_path  = "Severity"
        operator       = "Equals"
        expected_value = "High"
        property_type  = "String"
      }
    }
    rule_set {
      rule {
        property_path  = "Severity"
        operator       = "Equals"
        expected_value = "Medium"
        property_type  = "String"
      }
    }
  }

  source {
    event_source = "SecureScores"
  }

  source {
    event_source = "SecureScoreControls"
  }

  scopes = [data.azurerm_subscription.current.id]
}

############################################################
# AMBA Platform Action Group & Subscription FinOps Budget
############################################################

resource "azurerm_monitor_action_group" "amba_platform" {
  count               = var.enable_amba_alerts ? 1 : 0
  name                = "ag-amba-platform-${local.environment}"
  resource_group_name = azurerm_resource_group.sharedinfra_mdc_rg.name
  short_name          = "ambaplat"
  location            = "global"
  tags                = local.tags

  email_receiver {
    name                    = "platform-sre"
    email_address           = var.finops_alert_emails[0]
    use_common_alert_schema = true
  }
}

resource "azurerm_consumption_budget_subscription" "platform_monthly_budget" {
  count           = var.enable_finops_budgets ? 1 : 0
  name            = "budget-sub-platform-${local.environment}"
  subscription_id = data.azurerm_subscription.current.id
  amount          = var.monthly_budget_amount
  time_grain      = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.finops_alert_emails
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.finops_alert_emails
  }

  notification {
    enabled        = true
    threshold      = 110
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = var.finops_alert_emails
  }
}
