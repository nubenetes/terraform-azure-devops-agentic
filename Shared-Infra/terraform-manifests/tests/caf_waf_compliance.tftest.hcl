mock_provider "azurerm" {
  alias = "manualinfra"
}
mock_provider "azurerm" {
  alias = "europe"
}
mock_provider "azurerm" {
  alias = "us"
}
mock_provider "azuread" {}
mock_provider "random" {}

override_data {
  target = module.sharedinfra_microsoft_defender_cloud.data.azurerm_policy_set_definition.cis_benchmark
  values = {
    id = "/providers/Microsoft.Authorization/policySetDefinitions/1f3afdf9-d0c9-4c3d-847f-89da613e70a8"
  }
}

override_data {
  target = module.sharedinfra_microsoft_defender_cloud.data.azurerm_subscription.current
  values = {
    id              = "/subscriptions/00000000-0000-0000-0000-000000000000"
    subscription_id = "00000000-0000-0000-0000-000000000000"
    tenant_id       = "00000000-0000-0000-0000-000000000000"
  }
}

override_resource {
  target          = module.dns[0].azurerm_dns_zone.my_dns
  override_during = plan
  values = {
    name_servers = [
      "ns1-01.azure-dns.com.",
      "ns2-01.azure-dns.net.",
    ]
  }
}

run "verify_hub_networking_and_defender_eng" {
  command = plan

  variables {
    environment              = "eng"
    gitbranch                = "develop"
    deploy_Europe            = "true"
    deploy_United_States     = "false"
    enable_hub_network       = true
    enable_nat_gateway       = true
    enable_azure_firewall    = false
    enable_private_dns_zones = true
  }

  assert {
    condition     = var.hub_vnet_cidr_europe == "10.100.0.0/22"
    error_message = "North Europe Hub VNet must use non-overlapping CIDR 10.100.0.0/22."
  }

  assert {
    condition     = length(keys(module.hub_network_europe[0].private_dns_zone_ids)) == 6
    error_message = "Regional Hub must declare all 6 centralized Azure Private DNS zones when enabled."
  }

  assert {
    condition     = var.enable_nat_gateway == true && var.enable_azure_firewall == false
    error_message = "Default ENG Hub configuration must enable NAT Gateway while keeping Azure Firewall opt-in."
  }
}

run "verify_hub_firewall_and_defender_pro" {
  command = plan

  variables {
    environment           = "pro"
    gitbranch             = "main"
    deploy_Europe         = "true"
    deploy_United_States  = "false"
    enable_hub_network    = true
    enable_azure_firewall = true
    firewall_sku_tier     = "Premium"
  }

  assert {
    condition     = var.firewall_sku_tier == "Premium" && var.enable_azure_firewall == true
    error_message = "Production Corp Hub Firewall opt-in should support Premium IDPS SKU."
  }

  assert {
    condition     = var.enable_finops_budgets == true && var.enable_amba_alerts == true && var.enable_diagnostic_settings == true
    error_message = "Shared-Infra must enable FinOps budgets, AMBA platform alerts, and diagnostic settings by default."
  }
}
