output "tfstate_resource_group_name" {
  description = "Day-0 Remote State Resource Group name"
  value       = module.day0_foundation.tfstate_resource_group_name
}

output "tfstate_storage_account_name" {
  description = "Day-0 Remote State Storage Account name"
  value       = module.day0_foundation.tfstate_storage_account_name
}

output "tfstate_container_name" {
  description = "Day-0 Remote State Blob Container name"
  value       = module.day0_foundation.tfstate_container_name
}

output "tfstate_replication_type" {
  description = "Storage Account replication tier (GZRS in pro, ZRS in eng)"
  value       = module.day0_foundation.tfstate_replication_type
}

output "oidc_service_connections" {
  description = "Provisioned User Assigned Managed Identity client IDs for Azure DevOps OIDC"
  value       = module.day0_foundation.oidc_service_connections
}
