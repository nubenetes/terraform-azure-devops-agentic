output "tfstate_resource_group_name" {
  value = var.tfstate_resource_group_name
}

output "tfstate_storage_account_name" {
  value = var.tfstate_storage_account_name
}

output "tfstate_container_name" {
  value = var.tfstate_container_name
}

output "tfstate_replication_type" {
  value = local.replication_type
}

output "oidc_service_connections" {
  value = {
    for k, v in azurerm_user_assigned_identity.devops_oidc : k => {
      identity_id  = v.id
      client_id    = v.client_id
      principal_id = v.principal_id
      subject      = azurerm_federated_identity_credential.azdo_oidc[k].subject
    }
  }
}
