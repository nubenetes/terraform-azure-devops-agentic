################################################################################
# CAF-2026 Enterprise-Scale Management Group Hierarchy (Custom HCL)
################################################################################

resource "azurerm_management_group" "enterprise_root" {
  name                       = local.mg_names.root
  display_name               = "Enterprise Root (${upper(var.environment_suffix)})"
  parent_management_group_id = var.parent_management_group_id
}

resource "azurerm_management_group" "platform" {
  name                       = local.mg_names.platform
  display_name               = "Platform"
  parent_management_group_id = azurerm_management_group.enterprise_root.id
}

resource "azurerm_management_group" "platform_identity" {
  name                       = local.mg_names.platform_identity
  display_name               = "Platform - Identity"
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group" "platform_management" {
  name                       = local.mg_names.platform_management
  display_name               = "Platform - Management"
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group" "platform_connectivity" {
  name                       = local.mg_names.platform_connectivity
  display_name               = "Platform - Connectivity"
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group" "landing_zones" {
  name                       = local.mg_names.landing_zones
  display_name               = "Workload Landing Zones"
  parent_management_group_id = azurerm_management_group.enterprise_root.id
}

resource "azurerm_management_group" "lz_corp" {
  name                       = local.mg_names.lz_corp
  display_name               = "Workload Landing Zones - Corp (Private Hub-Spoke)"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

resource "azurerm_management_group" "lz_online" {
  name                       = local.mg_names.lz_online
  display_name               = "Workload Landing Zones - Online (Edge WAF v2)"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

resource "azurerm_management_group" "lz_ai" {
  name                       = local.mg_names.lz_ai
  display_name               = "Workload Landing Zones - AI and Data"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

resource "azurerm_management_group" "sandbox" {
  name                       = local.mg_names.sandbox
  display_name               = "Sandbox"
  parent_management_group_id = azurerm_management_group.enterprise_root.id
}

resource "azurerm_management_group" "decommissioned" {
  name                       = local.mg_names.decommissioned
  display_name               = "Decommissioned"
  parent_management_group_id = azurerm_management_group.enterprise_root.id
}

################################################################################
# Optional Subscription Associations (Enabled for Live Multi-Subscription Tenant)
################################################################################

resource "azurerm_management_group_subscription_association" "management" {
  count               = var.enable_subscription_associations ? 1 : 0
  management_group_id = azurerm_management_group.platform_management.id
  subscription_id     = "/subscriptions/${var.azure_subscription_management}"
}

resource "azurerm_management_group_subscription_association" "connectivity" {
  count               = var.enable_subscription_associations ? 1 : 0
  management_group_id = azurerm_management_group.platform_connectivity.id
  subscription_id     = "/subscriptions/${var.azure_subscription_connectivity}"
}

resource "azurerm_management_group_subscription_association" "identity" {
  count               = var.enable_subscription_associations ? 1 : 0
  management_group_id = azurerm_management_group.platform_identity.id
  subscription_id     = "/subscriptions/${var.azure_subscription_identity}"
}

resource "azurerm_management_group_subscription_association" "landing_zone_eng" {
  count               = var.enable_subscription_associations ? 1 : 0
  management_group_id = azurerm_management_group.lz_online.id
  subscription_id     = "/subscriptions/${var.azure_subscription_landing_zone_eng}"
}

resource "azurerm_management_group_subscription_association" "landing_zone_pro" {
  count               = var.enable_subscription_associations ? 1 : 0
  management_group_id = azurerm_management_group.lz_corp.id
  subscription_id     = "/subscriptions/${var.azure_subscription_landing_zone_pro}"
}

resource "azurerm_management_group_subscription_association" "landing_zone_ai" {
  count               = var.enable_subscription_associations ? 1 : 0
  management_group_id = azurerm_management_group.lz_ai.id
  subscription_id     = "/subscriptions/${var.azure_subscription_landing_zone_ai}"
}
