variable "location" { type = string }
variable "location_code" { type = string }
variable "client_names" { type = list(string) }
variable "secret_appGatewayListenerSecure" {
  type      = string
  sensitive = true
}
variable "secret_docker_registry_server_password" {
  type      = string
  sensitive = true
}
variable "secret_appclink_azure_devops_endpoint_pat" {
  type      = string
  sensitive = true
}
variable "rg_prefix" { type = string }
variable "environment" { type = string }
variable "gitbranch" { type = string }
variable "aad_tenant_id" { type = string }
variable "vnet_cidr" { type = string }
variable "subnet_cidr" { type = string }
variable "dns_parent_zone" { type = string }
variable "dns_child_zone" { type = string }
variable "dns_prefix" { type = string }
variable "dns_location_code" { type = string }
variable "enterprise_product" { type = string }
variable "appc_analysis_name" { type = string }
variable "appc_link_cloud_name" { type = string }
variable "sp_appc_link_object_id" { type = string }
variable "storage_prefix" { type = string }
variable "storage_account_tier" { type = string }
variable "storage_account_replication_type" { type = string }
variable "frontend_ip_configuration_name" { type = string }
variable "gateway_ip_configuration_name" { type = string }
variable "plan_sku" { type = string }
variable "docker_enable_ci" { type = string }
variable "test_user1" { type = string }
variable "test_admin" { type = string }
variable "appclink_onprem_azure_devops_pipeline_endpoint" { type = string }
variable "docker_registry" { type = string }
variable "docker_registry_username" {
  type      = string
  sensitive = true
}
variable "app_docker_image_appcore_front_spa" { type = string }
variable "app_docker_image_tag_appcore_front_spa" { type = string }
variable "app_docker_image_appcore_back_api" { type = string }
variable "app_docker_image_tag_appcore_back_api" { type = string }
variable "app_docker_image_appclink_cloud_api" { type = string }
variable "app_docker_image_tag_appclink_cloud_api" { type = string }
variable "app_docker_image_analysis_viewer_frontend" { type = string }
variable "app_docker_image_tag_analysis_viewer_frontend" { type = string }
variable "app_docker_image_analysis_viewer_backend" { type = string }
variable "app_docker_image_tag_analysis_viewer_backend" { type = string }
variable "aks_computation_azure_subscription_id" { type = string }
variable "k8s_cluster_name" { type = string }
variable "k8s_resource_group" {
  type      = string
  sensitive = true
}
variable "k8s_namespace" {
  type      = string
  sensitive = true
}
variable "vault_rbac_aad_developers_group_permissions" { type = string }
variable "vault_access_policy_compound_identity_appcore_back_api_app_role_admin_key_permissions" { type = list(string) }
variable "vault_access_policy_compound_identity_appcore_back_api_app_role_admin_secret_permissions" { type = list(string) }
variable "vault_access_policy_compound_identity_appcore_back_api_app_role_admin_certificate_permissions" { type = list(string) }
variable "vault_access_policy_compound_identity_appcore_back_api_app_role_viewer_key_permissions" { type = list(string) }
variable "vault_access_policy_compound_identity_appcore_back_api_app_role_viewer_secret_permissions" { type = list(string) }
variable "vault_access_policy_compound_identity_appcore_back_api_app_role_viewer_certificate_permissions" { type = list(string) }
variable "vault_access_policy_aad_developers_group_key_permissions" { type = list(string) }
variable "vault_access_policy_aad_developers_group_secret_permissions" { type = list(string) }
variable "vault_access_policy_aad_developers_group_certificate_permissions" { type = list(string) }
variable "aad_developers_group" { type = string }
variable "aad_developers_group_assigned_role" { type = string }
variable "aad_developers_group_storage_blob_assigned_role" { type = string }
variable "aad_administrators_group" { type = string }
variable "new_analysis_viewer_with_six_views" { type = bool }
variable "backup_policy_retention_daily" { type = number }
variable "backup_policy_retention_weekly" { type = number }
variable "backup_policy_retention_monthly" { type = number }
