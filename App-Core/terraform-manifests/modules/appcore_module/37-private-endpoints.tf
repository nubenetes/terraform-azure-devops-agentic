################################################################################
# Opt-In Azure Private Endpoints & Hub Private DNS Links (Zero-Trust Data Plane)
################################################################################

resource "azurerm_private_endpoint" "appcore_kv_agw" {
  count               = var.enable_private_endpoints ? 1 : 0
  name                = "pe-kv-agw-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  subnet_id           = azurerm_subnet.appcore_private_endpoints.id
  tags                = local.tags

  private_service_connection {
    name                           = "psc-kv-agw-${local.instance_environment}"
    private_connection_resource_id = azurerm_key_vault.appcore_keyvault_agw.id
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

resource "azurerm_private_endpoint" "appcore_kv_clients" {
  for_each            = var.enable_private_endpoints ? toset(var.client_names) : toset([])
  name                = "pe-kv-${each.value}-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  subnet_id           = azurerm_subnet.appcore_private_endpoints.id
  tags                = local.tags

  private_service_connection {
    name                           = "psc-kv-${each.value}-${local.instance_environment}"
    private_connection_resource_id = azurerm_key_vault.appcore_keyvault_myclient[each.key].id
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

resource "azurerm_private_endpoint" "appcore_storage_blob" {
  count               = var.enable_private_endpoints ? 1 : 0
  name                = "pe-st-blob-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  subnet_id           = azurerm_subnet.appcore_private_endpoints.id
  tags                = local.tags

  private_service_connection {
    name                           = "psc-st-blob-${local.instance_environment}"
    private_connection_resource_id = azurerm_storage_account.appcore.id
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

resource "azurerm_private_endpoint" "appcore_storage_file" {
  count               = var.enable_private_endpoints ? 1 : 0
  name                = "pe-st-file-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  subnet_id           = azurerm_subnet.appcore_private_endpoints.id
  tags                = local.tags

  private_service_connection {
    name                           = "psc-st-file-${local.instance_environment}"
    private_connection_resource_id = azurerm_storage_account.appcore.id
    subresource_names              = ["file"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = lookup(var.private_dns_zone_ids, "file", "") != "" ? [1] : []
    content {
      name                 = "pdzg-file"
      private_dns_zone_ids = [var.private_dns_zone_ids["file"]]
    }
  }
}

resource "azurerm_private_endpoint" "appcore_back_api" {
  count               = var.enable_private_endpoints ? 1 : 0
  name                = "pe-app-back-${local.instance_environment}"
  location            = local.location
  resource_group_name = azurerm_resource_group.appcore_rg.name
  subnet_id           = azurerm_subnet.appcore_private_endpoints.id
  tags                = local.tags

  private_service_connection {
    name                           = "psc-app-back-${local.instance_environment}"
    private_connection_resource_id = azurerm_linux_web_app.appcore_back_api.id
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
