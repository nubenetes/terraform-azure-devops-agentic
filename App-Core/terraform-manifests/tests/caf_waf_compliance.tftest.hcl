mock_provider "azurerm" {
  alias = "manualinfra"
}
mock_provider "azurerm" {
  alias = "europe"
}
mock_provider "azurerm" {
  alias = "us"
}
mock_provider "azuread" {}
mock_provider "mongodbatlas" {
  alias = "europe"
}
mock_provider "mongodbatlas" {
  alias = "us"
}
mock_provider "kubernetes" {
  alias = "europe"
}
mock_provider "kubernetes" {
  alias = "us"
}
mock_provider "random" {}
mock_provider "time" {}

override_data {
  target = module.europe[0].data.azurerm_client_config.current
  values = {
    object_id       = "00000000-0000-0000-0000-000000000010"
    tenant_id       = "00000000-0000-0000-0000-000000000000"
    subscription_id = "00000000-0000-0000-0000-000000000000"
  }
}

override_data {
  target = module.europe[0].data.azuread_client_config.current
  values = {
    object_id = "00000000-0000-0000-0000-000000000010"
    tenant_id = "00000000-0000-0000-0000-000000000000"
  }
}

override_data {
  target = module.europe[0].data.azuread_domains.aad_domains
  values = {
    domains = [
      {
        domain_name = "enterprise.com"
      }
    ]
  }
}

override_data {
  target = module.europe[0].data.azuread_application_published_app_ids.well_known
  values = {
    result = {
      MicrosoftGraph = "00000003-0000-0000-c000-000000000000"
      AzureKeyVault  = "cfa8b339-82a2-471a-a3c9-0fc0be7a4093"
      AzureStorage   = "e406a681-f3d4-42a8-90b6-c2b029497af1"
    }
  }
}

override_resource {
  target          = module.europe[0].mongodbatlas_advanced_cluster.cluster
  override_during = plan
  values = {
    connection_strings = [
      {
        standard_srv = "mongodb+srv://appcore-mock.example.mongodb.net"
      }
    ]
  }
}

variables {
  secret_appGatewayListenerSecure               = "dGVzdC1wZng="
  secret_docker_registry_server_password        = "mock-registry-password"
  secret_applink_azure_devops_endpoint_pat      = "mock-pat-token"
  secret_mongodb_atlas_public_key               = "mock-public-key"
  secret_mongodb_atlas_private_key              = "mock-private-key"
  secret_mongodb_atlas_dbadmin_password         = "mock-admin-password"
  secret_mongodb_atlas_dbuser_password          = "mock-user-password"
  applink_onprem_azure_devops_pipeline_endpoint = "https://dev.azure.com/enterprise/pipeline"
  aks_computation_azure_subscription_id         = "00000000-0000-0000-0000-000000000001"
}

run "verify_app_core_waf_policy_and_security_pro" {
  command = plan

  variables {
    environment                      = "pro"
    gitbranch                        = "main"
    deploy_Europe                    = "true"
    deploy_United_States             = "false"
    storage_account_replication_type = "GZRS"
  }

  assert {
    condition     = var.waf_policy_mode == "Prevention" && var.waf_drs_version == "2.1" && var.waf_bot_manager_version == "1.0"
    error_message = "App-Core WAF v2 policy must enforce Prevention mode with Microsoft_DefaultRuleSet 2.1 and BotManagerRuleSet 1.0."
  }

  assert {
    condition     = var.plan_sku == "P2v3"
    error_message = "App-Core App Service Plan must default to Premium v3 (P2v3)."
  }

  assert {
    condition     = length(var.availability_zones) == 3 && var.vault_soft_delete_retention_days == 90
    error_message = "App-Core must enforce 3 Availability Zones and 90-day Key Vault soft delete retention."
  }

  assert {
    condition     = var.storage_blob_versioning_enabled == true && var.storage_account_replication_type == "GZRS"
    error_message = "App-Core production storage must support GZRS replication and blob versioning."
  }

  assert {
    condition     = var.enable_diagnostic_settings == true && var.enable_amba_alerts == true && var.enable_finops_budgets == true && var.enable_service_plan_autoscale == true
    error_message = "App-Core must enable diagnostics, AMBA alerts, FinOps budgets, and Service Plan autoscale by default."
  }
}
