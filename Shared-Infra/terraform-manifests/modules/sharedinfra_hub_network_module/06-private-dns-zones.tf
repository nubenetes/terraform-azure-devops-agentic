################################################################################
# Centralized Azure Private Link DNS Zones (Hub-Scoped)
################################################################################

resource "azurerm_private_dns_zone" "hub_zones" {
  for_each            = var.enable_private_dns_zones ? toset(var.private_dns_zone_names) : toset([])
  name                = each.value
  resource_group_name = azurerm_resource_group.hub_rg.name
  tags                = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub_links" {
  for_each              = var.enable_private_dns_zones ? toset(var.private_dns_zone_names) : toset([])
  name                  = "link-hub-${replace(each.value, ".", "-")}"
  resource_group_name   = azurerm_resource_group.hub_rg.name
  private_dns_zone_name = azurerm_private_dns_zone.hub_zones[each.value].name
  virtual_network_id    = azurerm_virtual_network.hub_vnet.id
  registration_enabled  = false
  tags                  = local.tags
}
