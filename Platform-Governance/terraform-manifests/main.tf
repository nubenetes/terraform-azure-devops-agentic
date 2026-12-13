################################################################################
# CAF-2026 Platform Governance Stack (Custom In-House Module - No AVM)
################################################################################

module "caf_enterprise_scale" {
  source = "./modules/caf_management_groups_module"

  mg_prefix                           = var.mg_prefix
  environment_suffix                  = local.environment_suffix
  location                            = var.location
  parent_management_group_id          = local.effective_parent_mg_id
  allowed_locations                   = var.allowed_locations
  enable_mg_policy_assignments        = var.enable_mg_policy_assignments
  enable_subscription_associations    = var.enable_subscription_associations
  azure_subscription_management       = var.azure_subscription_management
  azure_subscription_connectivity     = var.azure_subscription_connectivity
  azure_subscription_identity         = var.azure_subscription_identity
  azure_subscription_landing_zone_eng = var.azure_subscription_landing_zone_eng
  azure_subscription_landing_zone_pro = var.azure_subscription_landing_zone_pro
  azure_subscription_landing_zone_ai  = var.azure_subscription_landing_zone_ai
}

check "caf_hierarchy_integrity" {
  assert {
    condition = (
      length(module.caf_enterprise_scale.management_group_names) == 11 &&
      contains(keys(module.caf_enterprise_scale.management_group_names), "root") &&
      contains(keys(module.caf_enterprise_scale.management_group_names), "platform") &&
      contains(keys(module.caf_enterprise_scale.management_group_names), "landing_zones") &&
      contains(keys(module.caf_enterprise_scale.management_group_names), "lz_ai")
    )
    error_message = "CAF Dec 2026 Enterprise-Scale hierarchy must expose all 11 tiers including root, platform, landing_zones, and lz_ai."
  }
}
