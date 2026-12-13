################################################################################
# Azure Well-Architected Framework (Dec 2026) — App-Catalog Per-Tenant
# Diagnostics, AMBA Alerts, Capacity Resilience Autoscale, FinOps Budget & Locks
################################################################################

resource "azurerm_monitor_diagnostic_setting" "appcatalog_kv_diag" {
  for_each                   = var.enable_diagnostic_settings ? toset(var.client_names) : toset([])
  name                       = "diag-kv-${each.value}-${local.instance_environment}"
  target_resource_id         = azurerm_key_vault.App-Catalog_keyvault[each.key].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.App-Catalog[each.key].id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "appcatalog_webapp_diag" {
  for_each                   = var.enable_diagnostic_settings ? toset(var.client_names) : toset([])
  name                       = "diag-app-${each.value}-${local.instance_environment}"
  target_resource_id         = azurerm_linux_web_app.App-Catalog[each.key].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.App-Catalog[each.key].id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "appcatalog_agw_diag" {
  for_each = toset([
    for c in var.client_names : c
    if var.enable_diagnostic_settings && contains(var.client_names_with_enabled_app_gateways, c)
  ])
  name                       = "diag-agw-${each.value}-${local.instance_environment}"
  target_resource_id         = azurerm_application_gateway.App-Catalog_agw[each.key].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.App-Catalog[each.key].id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_action_group" "appcatalog_amba" {
  for_each            = var.enable_amba_alerts ? toset(var.client_names) : toset([])
  name                = "ag-amba-${var.Enterprise_product}-${each.value}-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.App-Catalog_rg[each.key].name
  short_name          = "appcatamba"
  location            = "global"
  tags                = merge(local.tags, { Client = each.key })

  email_receiver {
    name                    = "tenant-ops"
    email_address           = var.alert_emails[0]
    use_common_alert_schema = true
  }
}

resource "azurerm_monitor_metric_alert" "appcatalog_webapp_http5xx" {
  for_each            = var.enable_amba_alerts ? toset(var.client_names) : toset([])
  name                = "amba-app-5xx-${each.value}-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.App-Catalog_rg[each.key].name
  scopes              = [azurerm_linux_web_app.App-Catalog[each.key].id]
  description         = "AMBA Baseline Alert: App-Catalog Tenant Web App HTTP 5xx errors exceeded threshold"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  tags                = merge(local.tags, { Client = each.key })

  criteria {
    metric_namespace = "Microsoft.Web/sites"
    metric_name      = "Http5xx"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 5
  }

  action {
    action_group_id = azurerm_monitor_action_group.appcatalog_amba[each.key].id
  }
}

resource "azurerm_monitor_metric_alert" "appcatalog_agw_unhealthy_hosts" {
  for_each = toset([
    for c in var.client_names : c
    if var.enable_amba_alerts && contains(var.client_names_with_enabled_app_gateways, c)
  ])
  name                = "amba-agw-unhealthy-${each.value}-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.App-Catalog_rg[each.key].name
  scopes              = [azurerm_application_gateway.App-Catalog_agw[each.key].id]
  description         = "AMBA Baseline Alert: App-Catalog Tenant Application Gateway detected unhealthy backend hosts"
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = merge(local.tags, { Client = each.key })

  criteria {
    metric_namespace = "Microsoft.Network/applicationGateways"
    metric_name      = "UnhealthyHostCount"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 0
  }

  action {
    action_group_id = azurerm_monitor_action_group.appcatalog_amba[each.key].id
  }
}

resource "azurerm_monitor_autoscale_setting" "appcatalog_plan_autoscale" {
  for_each            = var.enable_service_plan_autoscale ? toset(var.client_names) : toset([])
  name                = "autoscale-plan-${var.Enterprise_product}-${each.value}-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.App-Catalog_rg[each.key].name
  location            = local.location
  target_resource_id  = azurerm_service_plan.App-Catalog_service_plan[each.key].id
  tags                = merge(local.tags, { Client = each.key })

  profile {
    name = "waf-capacity-resilience"

    capacity {
      default = local.effective_plan_min_workers
      minimum = local.effective_plan_min_workers
      maximum = max(var.service_plan_max_workers, local.effective_plan_min_workers)
    }

    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = azurerm_service_plan.App-Catalog_service_plan[each.key].id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 75
      }
      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }

    rule {
      metric_trigger {
        metric_name        = "CpuPercentage"
        metric_resource_id = azurerm_service_plan.App-Catalog_service_plan[each.key].id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT10M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 30
      }
      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT10M"
      }
    }
  }
}

resource "azurerm_consumption_budget_resource_group" "appcatalog_rg_budget" {
  for_each          = var.enable_finops_budgets ? toset(var.client_names) : toset([])
  name              = "budget-${each.value}-${local.instance_environment}"
  resource_group_id = azurerm_resource_group.App-Catalog_rg[each.key].id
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

resource "azurerm_management_lock" "appcatalog_kv_lock" {
  for_each   = var.environment == "pro" && var.enable_resource_locks ? toset(var.client_names) : toset([])
  name       = "lock-kv-${each.value}-${local.instance_environment}"
  scope      = azurerm_key_vault.App-Catalog_keyvault[each.key].id
  lock_level = "CanNotDelete"
  notes      = "WAF Reliability Pillar: Protect Tenant Key Vault from accidental deletion"
}

resource "azurerm_management_lock" "appcatalog_storage_lock" {
  for_each   = var.environment == "pro" && var.enable_resource_locks ? toset(var.client_names) : toset([])
  name       = "lock-sa-${each.value}-${local.instance_environment}"
  scope      = azurerm_storage_account.sa_appanalysis[each.key].id
  lock_level = "CanNotDelete"
  notes      = "WAF Reliability Pillar: Protect Tenant Storage Account from accidental deletion"
}
