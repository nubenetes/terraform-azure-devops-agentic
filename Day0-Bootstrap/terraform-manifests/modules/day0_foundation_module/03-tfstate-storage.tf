################################################################################
# Day-0 Zero-Trust Terraform Remote State Storage (WAF Reliability & Security)
################################################################################

resource "azurerm_resource_group" "tfstate_rg" {
  name     = var.tfstate_resource_group_name
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "tfstate" {
  name                            = var.tfstate_storage_account_name
  resource_group_name             = azurerm_resource_group.tfstate_rg.name
  location                        = azurerm_resource_group.tfstate_rg.location
  account_tier                    = "Standard"
  account_replication_type        = local.replication_type
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = local.shared_key_fallback
  tags                            = local.tags

  blob_properties {
    versioning_enabled  = true
    change_feed_enabled = true

    delete_retention_policy {
      days = 30
    }

    container_delete_retention_policy {
      days = 30
    }
  }
}

resource "azurerm_storage_container" "tfstate" {
  name                  = var.tfstate_container_name
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

resource "azurerm_management_lock" "tfstate_sa_lock" {
  count      = var.environment == "pro" && var.enable_resource_locks ? 1 : 0
  name       = "lock-${var.tfstate_storage_account_name}"
  scope      = azurerm_storage_account.tfstate.id
  lock_level = "CanNotDelete"
  notes      = "Day-0 WAF Reliability Pillar: Prevent deletion of shared Terraform remote state backend"
}
