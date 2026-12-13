output "management_group_names" {
  description = "Map of CAF Management Group names"
  value       = local.mg_names
}

output "management_group_ids" {
  description = "Map of CAF Management Group resource IDs"
  value = {
    root                  = azurerm_management_group.enterprise_root.id
    platform              = azurerm_management_group.platform.id
    platform_identity     = azurerm_management_group.platform_identity.id
    platform_management   = azurerm_management_group.platform_management.id
    platform_connectivity = azurerm_management_group.platform_connectivity.id
    landing_zones         = azurerm_management_group.landing_zones.id
    lz_corp               = azurerm_management_group.lz_corp.id
    lz_online             = azurerm_management_group.lz_online.id
    lz_ai                 = azurerm_management_group.lz_ai.id
    sandbox               = azurerm_management_group.sandbox.id
    decommissioned        = azurerm_management_group.decommissioned.id
  }
}

output "assigned_policy_ids" {
  description = "List of assigned Management Group policy assignment IDs"
  value = compact([
    try(azurerm_management_group_policy_assignment.allowed_locations[0].id, ""),
    try(azurerm_management_group_policy_assignment.mcsb_root[0].id, ""),
    try(azurerm_management_group_policy_assignment.require_env_tag_rg[0].id, ""),
    try(azurerm_management_group_policy_assignment.storage_https_only[0].id, ""),
    try(azurerm_management_group_policy_assignment.kv_purge_protection[0].id, ""),
    try(azurerm_management_group_policy_assignment.require_cost_tag_rg[0].id, ""),
    try(azurerm_management_group_policy_assignment.inherit_cost_tag[0].id, ""),
    try(azurerm_management_group_policy_assignment.corp_deny_nic_public_ip[0].id, ""),
    try(azurerm_management_group_policy_assignment.corp_audit_storage_public_access[0].id, ""),
  ])
}
