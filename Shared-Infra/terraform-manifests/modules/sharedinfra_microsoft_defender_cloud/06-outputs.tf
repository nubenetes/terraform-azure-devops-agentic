output "log_analytics_workspace_id" {
  description = "Platform Management Log Analytics Workspace resource ID for Hub diagnostics routing"
  value       = azurerm_log_analytics_workspace.la_workspace.id
}

output "amba_action_group_id" {
  description = "Platform AMBA Action Group ID when enabled"
  value       = try(azurerm_monitor_action_group.amba_platform[0].id, null)
}
