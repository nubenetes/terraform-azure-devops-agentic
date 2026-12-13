output "hub_resource_group_name" {
  description = "Regional Hub Resource Group name"
  value       = azurerm_resource_group.hub_rg.name
}

output "hub_vnet_id" {
  description = "Regional Hub Virtual Network ID for Spoke VNet Peering"
  value       = azurerm_virtual_network.hub_vnet.id
}

output "hub_vnet_name" {
  description = "Regional Hub Virtual Network name"
  value       = azurerm_virtual_network.hub_vnet.name
}

output "hub_firewall_private_ip" {
  description = "Private IP address of Azure Firewall when enabled"
  value       = var.enable_azure_firewall ? azurerm_firewall.hub_firewall[0].ip_configuration[0].private_ip_address : null
}

output "private_dns_zone_ids" {
  description = "Map of Private DNS Zone names to resource IDs for Spoke Private Endpoints"
  value       = { for k, v in azurerm_private_dns_zone.hub_zones : k => v.id }
}
