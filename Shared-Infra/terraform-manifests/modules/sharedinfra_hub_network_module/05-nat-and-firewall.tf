################################################################################
# Regional Hub Egress: NAT Gateway (Default) + Opt-In Azure Firewall & Policy
################################################################################

resource "azurerm_public_ip" "hub_nat" {
  count               = var.enable_nat_gateway ? 1 : 0
  name                = "pip-nat-hub-${local.instance_environment}"
  location            = azurerm_resource_group.hub_rg.location
  resource_group_name = azurerm_resource_group.hub_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = [var.availability_zones[0]]
  tags                = local.tags
}

resource "azurerm_nat_gateway" "hub_nat" {
  count                   = var.enable_nat_gateway ? 1 : 0
  name                    = "nat-hub-${local.instance_environment}"
  location                = azurerm_resource_group.hub_rg.location
  resource_group_name     = azurerm_resource_group.hub_rg.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 10
  zones                   = [var.availability_zones[0]]
  tags                    = local.tags
}

resource "azurerm_nat_gateway_public_ip_association" "hub_nat" {
  count                = var.enable_nat_gateway ? 1 : 0
  nat_gateway_id       = azurerm_nat_gateway.hub_nat[0].id
  public_ip_address_id = azurerm_public_ip.hub_nat[0].id
}

resource "azurerm_subnet_nat_gateway_association" "hub_shared_services" {
  count          = var.enable_nat_gateway ? 1 : 0
  subnet_id      = azurerm_subnet.hub_shared_services.id
  nat_gateway_id = azurerm_nat_gateway.hub_nat[0].id
}

################################################################################
# Opt-In Azure Firewall & Firewall Policy (Zero-Trust Hub Inspection)
################################################################################

resource "azurerm_public_ip" "hub_firewall" {
  count               = var.enable_azure_firewall ? 1 : 0
  name                = "pip-afw-hub-${local.instance_environment}"
  location            = azurerm_resource_group.hub_rg.location
  resource_group_name = azurerm_resource_group.hub_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = var.availability_zones
  tags                = local.tags
}

resource "azurerm_firewall_policy" "hub_firewall_policy" {
  count                    = var.enable_azure_firewall ? 1 : 0
  name                     = "afwp-hub-${local.instance_environment}"
  location                 = azurerm_resource_group.hub_rg.location
  resource_group_name      = azurerm_resource_group.hub_rg.name
  sku                      = var.firewall_sku_tier
  threat_intelligence_mode = "Deny"
  tags                     = local.tags

  dns {
    proxy_enabled = true
  }
}

resource "azurerm_firewall" "hub_firewall" {
  count               = var.enable_azure_firewall ? 1 : 0
  name                = "afw-hub-${local.instance_environment}"
  location            = azurerm_resource_group.hub_rg.location
  resource_group_name = azurerm_resource_group.hub_rg.name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.firewall_sku_tier
  firewall_policy_id  = azurerm_firewall_policy.hub_firewall_policy[0].id
  zones               = var.availability_zones
  tags                = local.tags

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.azure_firewall.id
    public_ip_address_id = azurerm_public_ip.hub_firewall[0].id
  }
}

resource "azurerm_monitor_diagnostic_setting" "hub_firewall_diag" {
  count                      = var.enable_azure_firewall && var.enable_diagnostic_settings ? 1 : 0
  name                       = "diag-afw-hub-${local.instance_environment}"
  target_resource_id         = azurerm_firewall.hub_firewall[0].id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_management_lock" "hub_vnet_lock" {
  count      = var.environment == "pro" && var.enable_resource_locks ? 1 : 0
  name       = "lock-hub-vnet-${local.instance_environment}"
  scope      = azurerm_virtual_network.hub_vnet.id
  lock_level = "CanNotDelete"
  notes      = "WAF Reliability Pillar: Protect Regional Hub VNet from accidental deletion"
}
