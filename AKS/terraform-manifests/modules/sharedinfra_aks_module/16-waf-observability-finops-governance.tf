################################################################################
# Azure Well-Architected Framework (Dec 2026) — AKS Operational Excellence,
# AMBA Baseline Alerts, FinOps Consumption Budget & Production Lock
################################################################################

resource "azurerm_monitor_diagnostic_setting" "aks_control_plane" {
  count                      = var.enable_diagnostic_settings ? 1 : 0
  name                       = "diag-${local.aks_cluster_name}"
  target_resource_id         = azurerm_kubernetes_cluster.aks_cluster.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.aks_cluster.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_action_group" "aks_amba" {
  count               = var.enable_amba_alerts ? 1 : 0
  name                = "ag-amba-${local.aks_cluster_name}"
  resource_group_name = azurerm_resource_group.rg_aks.name
  short_name          = "aksamba"
  location            = "global"
  tags                = local.tags

  email_receiver {
    name                    = "aks-platform-sre"
    email_address           = var.alert_emails[0]
    use_common_alert_schema = true
  }
}

resource "azurerm_monitor_metric_alert" "aks_node_cpu_high" {
  count               = var.enable_amba_alerts ? 1 : 0
  name                = "amba-aks-cpu-${local.environment}"
  resource_group_name = azurerm_resource_group.rg_aks.name
  scopes              = [azurerm_kubernetes_cluster.aks_cluster.id]
  description         = "AMBA Baseline Alert: AKS node CPU utilization exceeded 85%"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  tags                = local.tags

  criteria {
    metric_namespace = "Microsoft.ContainerService/managedClusters"
    metric_name      = "node_cpu_usage_percentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 85
  }

  action {
    action_group_id = azurerm_monitor_action_group.aks_amba[0].id
  }
}

resource "azurerm_monitor_metric_alert" "aks_node_memory_high" {
  count               = var.enable_amba_alerts ? 1 : 0
  name                = "amba-aks-mem-${local.environment}"
  resource_group_name = azurerm_resource_group.rg_aks.name
  scopes              = [azurerm_kubernetes_cluster.aks_cluster.id]
  description         = "AMBA Baseline Alert: AKS node memory working set exceeded 85%"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  tags                = local.tags

  criteria {
    metric_namespace = "Microsoft.ContainerService/managedClusters"
    metric_name      = "node_memory_working_set_percentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 85
  }

  action {
    action_group_id = azurerm_monitor_action_group.aks_amba[0].id
  }
}

resource "azurerm_consumption_budget_resource_group" "aks_rg_budget" {
  count             = var.enable_finops_budgets ? 1 : 0
  name              = "budget-${local.resource_group_name}"
  resource_group_id = azurerm_resource_group.rg_aks.id
  amount            = var.monthly_budget_amount
  time_grain        = "Monthly"

  time_period {
    start_date = var.budget_start_date
  }

  notification {
    enabled        = true
    threshold      = 80
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.alert_emails
  }

  notification {
    enabled        = true
    threshold      = 100
    operator       = "GreaterThan"
    threshold_type = "Actual"
    contact_emails = var.alert_emails
  }

  notification {
    enabled        = true
    threshold      = 110
    operator       = "GreaterThan"
    threshold_type = "Forecasted"
    contact_emails = var.alert_emails
  }
}

resource "azurerm_management_lock" "aks_law_lock" {
  count      = var.environment == "pro" && var.enable_resource_locks ? 1 : 0
  name       = "lock-law-${local.aks_cluster_name}"
  scope      = azurerm_log_analytics_workspace.aks_cluster.id
  lock_level = "CanNotDelete"
  notes      = "WAF Reliability Pillar: Protect AKS Audit Log Analytics Workspace from accidental deletion"
}
