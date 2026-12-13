################################################################################
# Day-0 Passwordless OIDC Workload Identity Federation (Azure DevOps -> Entra)
################################################################################

resource "azurerm_user_assigned_identity" "devops_oidc" {
  for_each            = var.azdo_service_connections
  name                = "id-${each.key}-${local.instance_env}"
  resource_group_name = azurerm_resource_group.tfstate_rg.name
  location            = azurerm_resource_group.tfstate_rg.location
  tags                = merge(local.tags, { ServiceConnection = each.key, RoleScope = each.value })
}

resource "azurerm_federated_identity_credential" "azdo_oidc" {
  for_each                  = var.azdo_service_connections
  name                      = "fic-${each.key}-${local.instance_env}"
  user_assigned_identity_id = azurerm_user_assigned_identity.devops_oidc[each.key].id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = local.oidc_issuer_url
  subject                   = "sc://${var.azdo_organization_name}/${var.azdo_project_name}/${each.key}"
}

resource "azurerm_role_assignment" "tfstate_blob_contributor" {
  for_each                         = var.azdo_service_connections
  scope                            = azurerm_storage_account.tfstate.id
  role_definition_name             = "Storage Blob Data Contributor"
  principal_id                     = azurerm_user_assigned_identity.devops_oidc[each.key].principal_id
  skip_service_principal_aad_check = true
}
