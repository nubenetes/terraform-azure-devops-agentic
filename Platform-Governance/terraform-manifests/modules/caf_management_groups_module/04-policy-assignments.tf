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
