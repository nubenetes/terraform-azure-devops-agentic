data "azurerm_client_config" "current" {}
data "azurerm_subscription" "current" {}

output "myResourceGroup" {
  value = azurerm_resource_group.appcore_rg.name
}
output "myAzureSubscription" {
  value = data.azurerm_client_config.current.subscription_id
}
output "myAzureTenantId" {
  value = data.azurerm_client_config.current.tenant_id
}
output "dns_zone" {
  value = local.dns_zone
}
output "myAzureSubscription_id" {
  value = data.azurerm_subscription.current.id
}
output "myAzureSubscription_display_name" {
  value = data.azurerm_subscription.current.display_name
}
output "myAzureSubscription_tenant_id" {
  value = data.azurerm_subscription.current.tenant_id
}
output "myAzureSubscription_state" {
  value = data.azurerm_subscription.current.state
}
output "myAzureSubscription_location_placement_id" {
  value = data.azurerm_subscription.current.location_placement_id
}
output "myAzureSubscription_quota_id" {
  value = data.azurerm_subscription.current.quota_id
}
output "myAzureSubscription_spending_limit" {
  value = data.azurerm_subscription.current.spending_limit
}
output "enterprise_product" {
  value = var.enterprise_product
}
output "id_linux_webapp_appcore_front_spa" {
  value = null
}
output "application_id_appcore_front_spa" {
  value = null
}
output "id_linux_webapp_appcore_back_api" {
  value = null
}
output "id_linux_webapp_appclink_cloud_api" {
  value = null
}
output "id_linux_webapp_appcanalysis_pdf_renderer" {
  value = null
}
output "id_linux_webapp_appcanalysis_viewer_front_spa" {
  value = null
}
output "appcore_keyvault_agw" {
  value = null
}
output "keyvault_cert_secret_identifier" {
  value = null
}
output "myCertificateName" {
  value = null
}
output "certificate_thumbprint" {
  value = null
}
output "list_of_viewers" {
  value = [for e in var.client_names : "${e}-viewer-${local.instance_environment}"]
}
output "list_of_client_login_pages" {
  value = [for e in var.client_names : "https://${e}-${local.appcore_fqdn}/login"]
}
output "login_page" {
  value = "https://${local.appcore_fqdn}/login"
}
output "azure_portal_url_with_resource_group" {
  value = "https://portal.azure.com/#@${data.azurerm_client_config.current.tenant_id}/resource/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${azurerm_resource_group.appcore_rg.name}/overview"
}
output "test_user1_credentials" {
  value     = {}
  sensitive = true
}
output "test_admin_credentials" {
  value     = {}
  sensitive = true
}
output "list_of_test_users" {
  value = [var.test_user1, var.test_admin]
}
output "list_of_client_names" {
  value = tolist(var.client_names)
}
output "gitbranch" {
  value = var.gitbranch
}
output "list_log_analytics_workspace_id" {
  value = null
}
output "map_list_log_analytics_workspaces" {
  value = {}
}
output "cosmosdb_account_endpoint" {
  value = azurerm_cosmosdb_account.db.endpoint
}
output "cosmosdb_primary_mongodb_connection_string" {
  value     = azurerm_cosmosdb_account.db.primary_mongodb_connection_string
  sensitive = true
}
