mock_provider "azurerm" {}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.enterprise_root
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-root"
  }
}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.platform
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-platform"
  }
}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.landing_zones
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-landingzones"
  }
}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.lz_corp
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-lz-corp"
  }
}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.platform_management
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-management"
  }
}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.platform_connectivity
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-connectivity"
  }
}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.platform_identity
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-identity"
  }
}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.lz_online
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-lz-online"
  }
}

override_resource {
  target = module.caf_enterprise_scale.azurerm_management_group.lz_ai
  values = {
    id = "/providers/Microsoft.Management/managementGroups/mg-caf-lz-ai"
  }
}

run "verify_caf_management_group_hierarchy_eng_develop" {
  command = apply

  variables {
    environment                      = "eng"
    gitbranch                        = "develop"
    mg_prefix                        = "caf"
    enable_mg_policy_assignments     = true
    enable_subscription_associations = false
  }

  assert {
    condition     = module.caf_enterprise_scale.management_group_names["root"] == "mg-caf-deng-root"
    error_message = "Develop ENG CAF root management group name must follow mg-caf-deng-root convention."
  }

  assert {
    condition     = contains(keys(module.caf_enterprise_scale.management_group_names), "platform_connectivity")
    error_message = "CAF hierarchy must define a dedicated platform_connectivity management group."
  }

  assert {
    condition     = contains(keys(module.caf_enterprise_scale.management_group_names), "lz_corp") && contains(keys(module.caf_enterprise_scale.management_group_names), "lz_online") && contains(keys(module.caf_enterprise_scale.management_group_names), "lz_ai")
    error_message = "CAF Dec 2026 hierarchy must separate lz_corp, lz_online, and lz_ai workload landing zones."
  }

  assert {
    condition     = length(module.caf_enterprise_scale.assigned_policy_ids) == 9
    error_message = "CAF Dec 2026 baseline must assign all 9 Management Group Policy guardrails when enabled."
  }
}

run "verify_caf_management_group_hierarchy_pro_main" {
  command = apply

  variables {
    environment                      = "pro"
    gitbranch                        = "main"
    mg_prefix                        = "caf"
    enable_mg_policy_assignments     = true
    enable_subscription_associations = true
  }

  assert {
    condition     = module.caf_enterprise_scale.management_group_names["root"] == "mg-caf-pro-root"
    error_message = "Main PRO CAF root management group name must follow mg-caf-pro-root convention."
  }

  assert {
    condition     = module.caf_enterprise_scale.management_group_names["landing_zones"] == "mg-caf-pro-landingzones" && module.caf_enterprise_scale.management_group_names["lz_ai"] == "mg-caf-pro-lz-ai"
    error_message = "Main PRO CAF Workload Landing Zones must follow mg-caf-pro-landingzones and mg-caf-pro-lz-ai conventions."
  }
}
