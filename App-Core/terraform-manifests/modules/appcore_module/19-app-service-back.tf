# Boilerplates:
# https://github.com/hashicorp/terraform-provider-azurerm/blob/main/examples/app-service-certificate/stored-in-keyvault/main.tf
# https://github.com/hashicorp/terraform-provider-azurerm/tree/main/examples/app-service

# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/app_service_plan
# https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_web_app

#######################################################################################
# Environment variables and app settings in Azure App Service
# https://learn.microsoft.com/en-us/azure/app-service/reference-app-settings
#######################################################################################

#######################################################################################
# App Service 5: Enterprise App-Core PDF Renderer
# backendPool:  app-corecore-pdf-renderer-dev
#######################################################################################
resource "azurerm_linux_web_app" "app-analysis_pdf_renderer" {
  name                          = local.app_name_pdf_renderer
  location                      = local.location
  resource_group_name           = azurerm_resource_group.appcore_rg.name
  service_plan_id               = azurerm_service_plan.appcore_service_plan.id
  https_only                    = true
  public_network_access_enabled = !var.enable_private_endpoints
  virtual_network_subnet_id     = var.enable_vnet_integration ? azurerm_subnet.appcore_webapps.id : null
  tags                          = local.tags
  site_config {
    ftps_state             = "Disabled"
    minimum_tls_version    = "1.2"
    http2_enabled          = true
    vnet_route_all_enabled = var.enable_vnet_integration
    application_stack {
      docker_image_name        = "${var.app_docker_image_pdf_renderer}:${var.app_docker_image_tag_pdf_renderer}"
      docker_registry_url      = var.docker_registry
      docker_registry_username = var.docker_registry_username
      docker_registry_password = var.secret_docker_registry_server_password
    }
  }

  app_settings = {
    # DOCKER_REGISTRY_SERVER_* managed by site_config.application_stack in AzureRM v4
    DOCKER_ENABLE_CI = var.docker_enable_ci
    WEBSITES_PORT    = 3003 # this is required for custom containers. To manually configure a custom port, use the EXPOSE instruction in the Dockerfile and the app setting, WEBSITES_PORT, with a port value to bind on the container.
  }
  logs {
    application_logs {
      azure_blob_storage { # Optional
        level             = "Verbose"
        retention_in_days = 0
        sas_url           = data.azurerm_storage_account_blob_container_sas.appcore.sas
      }
      file_system_level = "Verbose"
    }
    detailed_error_messages = true
    failed_request_tracing  = true
    http_logs {
      azure_blob_storage {
        retention_in_days = 0
        sas_url           = data.azurerm_storage_account_blob_container_sas.appcore.sas
      }
    }
  }
  depends_on = [
    azurerm_service_plan.appcore_service_plan,
    azurerm_storage_account.appcore,
  ]
}


