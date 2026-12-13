##############################################################################################################################################################################
# Example Usage: Attaching a Container Registry to a Kubernetes Cluster
# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/container_registry#example-usage-attaching-a-container-registry-to-a-kubernetes-cluster
##############################################################################################################################################################################

resource "azurerm_container_registry" "acr" {
  name                = local.acr_name
  resource_group_name = azurerm_resource_group.rg_aks.name
  location            = azurerm_resource_group.rg_aks.location
  sku                 = "Premium"
  admin_enabled       = false
  tags                = local.tags
}

resource "azurerm_role_assignment" "acr" {
  principal_id                     = try(azurerm_kubernetes_cluster.aks_cluster.kubelet_identity[0].object_id, azurerm_user_assigned_identity.aks_cluster.principal_id)
  role_definition_name             = "AcrPull"
  scope                            = azurerm_container_registry.acr.id
  skip_service_principal_aad_check = true
}