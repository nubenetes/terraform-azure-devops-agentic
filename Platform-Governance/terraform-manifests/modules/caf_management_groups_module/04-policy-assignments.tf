################################################################################
# CAF-2026 Management Group Policy Guardrails (Policy-as-Code)
# Note: Management group policy assignment names cannot exceed 24 characters.
################################################################################

resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-allowed-locations"
  display_name         = "CAF Allowed Azure Locations"
  description          = "Restricts deployments to sovereign/approved Hub-Spoke regions."
  management_group_id  = azurerm_management_group.enterprise_root.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"
  enforce              = true
  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

resource "azurerm_management_group_policy_assignment" "mcsb_root" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-mcsb-baseline"
  display_name         = "CAF Microsoft Cloud Security Benchmark"
  description          = "Audits compliance with Microsoft Cloud Security Benchmark across all Landing Zones."
  management_group_id  = azurerm_management_group.enterprise_root.id
  policy_definition_id = "/providers/Microsoft.Authorization/policySetDefinitions/1f3afdf9-d0c9-4c3d-847f-89da613e70a8"
  location             = var.location
  enforce              = true
  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_management_group_policy_assignment" "require_env_tag_rg" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-req-rg-env-tag"
  display_name         = "CAF Require Environment Tag on Resource Groups"
  description          = "Enforces mandatory Environment FinOps & governance tag on Landing Zone resource groups."
  management_group_id  = azurerm_management_group.landing_zones.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025"
  enforce              = true
  parameters = jsonencode({
    tagName = {
      value = "Environment"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "storage_https_only" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-sa-https-only"
  display_name         = "CAF Enforce HTTPS Transfer on Storage Accounts"
  description          = "Denies unencrypted HTTP storage account provisioning in Landing Zones."
  management_group_id  = azurerm_management_group.landing_zones.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"
  enforce              = true
}

resource "azurerm_management_group_policy_assignment" "kv_purge_protection" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-kv-purge-protect"
  display_name         = "CAF Audit Key Vault Purge Protection"
  description          = "Audits Azure Key Vault instances in Corp Landing Zones for soft-delete & purge protection."
  management_group_id  = azurerm_management_group.lz_corp.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0b60c0b2-2dc2-4e1c-b5c9-abbed971de53"
  enforce              = false
}

resource "azurerm_management_group_policy_assignment" "require_cost_tag_rg" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-req-rg-cost-tag"
  display_name         = "CAF Require CostCentre Tag on Resource Groups"
  description          = "Enforces mandatory CostCentre FinOps attribution tag on Workload Landing Zone resource groups."
  management_group_id  = azurerm_management_group.landing_zones.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025"
  enforce              = true
  parameters = jsonencode({
    tagName = {
      value = "CostCentre"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "inherit_cost_tag" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-inh-cost-tag"
  display_name         = "CAF Inherit CostCentre Tag from Resource Group"
  description          = "Automatically propagates the CostCentre FinOps tag from parent resource groups to child resources."
  management_group_id  = azurerm_management_group.landing_zones.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/ea3f2387-9b95-492a-a190-fcdc54f7b070"
  location             = var.location
  enforce              = true
  identity {
    type = "SystemAssigned"
  }
  parameters = jsonencode({
    tagName = {
      value = "CostCentre"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "corp_deny_nic_public_ip" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-corp-no-pip"
  display_name         = "CAF Deny Public IP on Corp NICs"
  description          = "Prevents direct Public IP attachment on network interfaces inside Corp Private Hub-Spoke Landing Zones."
  management_group_id  = azurerm_management_group.lz_corp.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/83a86a26-fd1f-447c-b59d-e51f44264114"
  enforce              = true
}

resource "azurerm_management_group_policy_assignment" "corp_audit_storage_public_access" {
  count                = var.enable_mg_policy_assignments ? 1 : 0
  name                 = "caf-corp-sa-nopub"
  display_name         = "CAF Audit Storage Public Network Access in Corp"
  description          = "Audits storage accounts inside Corp Workload Landing Zones to disable public network access in favor of Private Link."
  management_group_id  = azurerm_management_group.lz_corp.id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/b2982f36-99f2-4db5-8eff-283140c09693"
  enforce              = false
}
