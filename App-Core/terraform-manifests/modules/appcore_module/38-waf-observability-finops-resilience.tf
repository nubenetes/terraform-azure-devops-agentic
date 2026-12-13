################################################################################
# Azure Well-Architected Framework (Dec 2026) — App-Core Operational Excellence,
# AMBA Baseline Alerts, Capacity Resilience Autoscale, FinOps Budget & Locks
################################################################################

resource "azurerm_monitor_diagnostic_setting" "appcore_agw_diag" {
  count                      = var.enable_diagnostic_settings ? 1 : 0
  name                       = "diag-agw-${var.Enterprise_product}-${local.instance_environment}"
  target_resource_id         = azurerm_application_gateway.appcore_agw.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.appcore_back.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "appcore_kv_agw_diag" {
  count                      = var.enable_diagnostic_settings ? 1 : 0
  name                       = "diag-kv-agw-${local.instance_environment}"
  target_resource_id         = azurerm_key_vault.appcore_keyvault_agw.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.appcore_back.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "appcore_kv_clients_diag" {
  for_each                   = var.enable_diagnostic_settings ? toset(var.client_names) : toset([])
  name                       = "diag-kv-${each.value}-${local.instance_environment}"
  target_resource_id         = azurerm_key_vault.appcore_keyvault_myclient[each.key].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.appcore_back.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "appcore_back_api_diag" {
  count                      = var.enable_diagnostic_settings ? 1 : 0
  name                       = "diag-app-back-${local.instance_environment}"
  target_resource_id         = azurerm_linux_web_app.appcore_back_api.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.appcore_back.id

  enabled_log {
    category_group = "allLogs"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_action_group" "appcore_amba" {
  count               = var.enable_amba_alerts ? 1 : 0
  name                = "ag-amba-${var.Enterprise_product}-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.appcore_rg.name
  short_name          = "appcoreamba"
  location            = "global"
  tags                = local.tags

  email_receiver {
    name                    = "workload-ops"
    email_address           = var.alert_emails[0]
    use_common_alert_schema = true
  }
}

resource "azurerm_monitor_metric_alert" "appcore_agw_unhealthy_hosts" {
  count               = var.enable_amba_alerts ? 1 : 0
  name                = "amba-agw-unhealthy-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.appcore_rg.name
  scopes              = [azurerm_application_gateway.appcore_agw.id]
  description         = "AMBA Baseline Alert: Application Gateway detected unhealthy backend hosts"
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = local.tags

  criteria {
    metric_namespace = "Microsoft.Network/applicationGateways"
    metric_name      = "UnhealthyHostCount"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 0
  }

  action {
    action_group_id = azurerm_monitor_action_group.appcore_amba[0].id
  }
}

resource "azurerm_monitor_metric_alert" "appcore_webapp_http5xx" {
  count               = var.enable_amba_alerts ? 1 : 0
  name                = "amba-api-5xx-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.appcore_rg.name
  scopes              = [azurerm_linux_web_app.appcore_back_api.id]
  description         = "AMBA Baseline Alert: App-Core Backend API HTTP 5xx errors exceeded threshold"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  tags                = local.tags

  criteria {
    metric_namespace = "Microsoft.Web/sites"
    metric_name      = "Http5xx"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 5
  }

  action {
    action_group_id = azurerm_monitor_action_group.appcore_amba[0].id
  }
}

resource "azurerm_monitor_metric_alert" "appcore_plan_cpu" {
  count               = var.enable_amba_alerts ? 1 : 0
  name                = "amba-plan-cpu-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.appcore_rg.name
  scopes              = [azurerm_service_plan.appcore_service_plan.id]
  description         = "AMBA Baseline Alert: App-Core Service Plan CPU exceeded 85%"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT15M"
  tags                = local.tags

  criteria {
    metric_namespace = "Microsoft.Web/serverfarms"
    metric_name      = "CpuPercentage"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = 85
  }

  action {
    action_group_id = azurerm_monitor_action_group.appcore_amba[0].id
  }
}

resource "azurerm_monitor_autoscale_setting" "appcore_plan_autoscale" {
  count               = var.enable_service_plan_autoscale ? 1 : 0
  name                = "autoscale-plan-${var.Enterprise_product}-${local.instance_environment}"
  resource_group_name = azurerm_resource_group.appcore_rg.name
  location            = local.location
  target_resource_id  = azurerm_service_plan.appcore_service_plan.id
  tags                = local.tags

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
        metric_resource_id = azurerm_service_plan.appcore_service_plan.id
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
        metric_resource_id = azurerm_service_plan.appcore_service_plan.id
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

resource "azurerm_consumption_budget_resource_group" "appcore_rg_budget" {
  count             = var.enable_finops_budgets ? 1 : 0
  name              = "budget-${local.resource_group_name}"
  resource_group_id = azurerm_resource_group.appcore_rg.id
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

resource "azurerm_management_lock" "appcore_kv_lock" {
  count      = var.environment == "pro" && var.enable_resource_locks ? 1 : 0
  name       = "lock-kv-agw-${local.instance_environment}"
  scope      = azurerm_key_vault.appcore_keyvault_agw.id
  lock_level = "CanNotDelete"
  notes      = "WAF Reliability Pillar: Protect App-Core Key Vault from accidental deletion"
}

resource "azurerm_management_lock" "appcore_storage_lock" {
  count      = var.environment == "pro" && var.enable_resource_locks ? 1 : 0
  name       = "lock-sa-${local.instance_environment}"
  scope      = azurerm_storage_account.appcore.id
  lock_level = "CanNotDelete"
  notes      = "WAF Reliability Pillar: Protect App-Core Storage Account from accidental deletion"
}
