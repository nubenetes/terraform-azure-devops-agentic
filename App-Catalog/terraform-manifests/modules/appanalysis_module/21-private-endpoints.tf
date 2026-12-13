################################################################################
# Opt-In Azure Private Endpoints & Hub Private DNS Links (Zero-Trust Data Plane)
################################################################################

resource "azurerm_private_endpoint" "App-Catalog_kv" {
  for_each            = var.enable_private_endpoints ? toset(var.client_names) : toset([])
  name                = "pe-kv-${var.Enterprise_product}-${each.value}-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.App-Catalog_rg[each.key].name
  subnet_id           = azurerm_subnet.App-Catalog_private_endpoints[each.key].id
  tags                = merge(local.tags, { Client = each.key })

  private_service_connection {
    name                           = "psc-kv-${each.value}-${local.instance_environment}"
    private_connection_resource_id = azurerm_key_vault.App-Catalog_keyvault[each.key].id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = lookup(var.private_dns_zone_ids, "vault", "") != "" ? [1] : []
    content {
      name                 = "pdzg-vault"
      private_dns_zone_ids = [var.private_dns_zone_ids["vault"]]
    }
  }
}

resource "azurerm_private_endpoint" "App-Catalog_storage_blob" {
  for_each            = var.enable_private_endpoints ? toset(var.client_names) : toset([])
  name                = "pe-st-blob-${each.value}-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.App-Catalog_rg[each.key].name
  subnet_id           = azurerm_subnet.App-Catalog_private_endpoints[each.key].id
  tags                = merge(local.tags, { Client = each.key })

  private_service_connection {
    name                           = "psc-st-blob-${each.value}-${local.instance_environment}"
    private_connection_resource_id = azurerm_storage_account.sa_appanalysis[each.key].id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = lookup(var.private_dns_zone_ids, "blob", "") != "" ? [1] : []
    content {
      name                 = "pdzg-blob"
      private_dns_zone_ids = [var.private_dns_zone_ids["blob"]]
    }
  }
}

resource "azurerm_private_endpoint" "App-Catalog_webapp" {
  for_each            = var.enable_private_endpoints ? toset(var.client_names) : toset([])
  name                = "pe-app-${each.value}-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.App-Catalog_rg[each.key].name
  subnet_id           = azurerm_subnet.App-Catalog_private_endpoints[each.key].id
  tags                = merge(local.tags, { Client = each.key })

  private_service_connection {
    name                           = "psc-app-${each.value}-${local.instance_environment}"
    private_connection_resource_id = azurerm_linux_web_app.App-Catalog[each.key].id
    subresource_names              = ["sites"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = lookup(var.private_dns_zone_ids, "sites", "") != "" ? [1] : []
    content {
      name                 = "pdzg-sites"
      private_dns_zone_ids = [var.private_dns_zone_ids["sites"]]
    }
  }
}
