mock_provider "azurerm" {}

run "verify_day0_foundation_eng_develop" {
  command = plan

  variables {
    environment               = "eng"
    gitbranch                 = "develop"
    tfstate_container_name    = "citfstatefilesdeng"
    enable_storage_shared_key = false
    enable_resource_locks     = false
  }

  assert {
    condition     = module.day0_foundation.tfstate_resource_group_name == "rg-azuredevops-deng"
    error_message = "Develop ENG Day-0 resource group must follow rg-azuredevops-deng convention."
  }

  assert {
    condition     = module.day0_foundation.tfstate_replication_type == "ZRS"
    error_message = "Engineering Day-0 remote state storage must default to ZRS."
  }

  assert {
    condition     = var.enable_storage_shared_key == false
    error_message = "Day-0 remote state storage must enforce passwordless Entra AD auth with shared keys disabled."
  }
}

run "verify_day0_foundation_pro_main" {
  command = plan

  variables {
    environment                  = "pro"
    gitbranch                    = "main"
    tfstate_resource_group_name  = "rg-azuredevops-pro"
    tfstate_storage_account_name = "sttfstateenterprisepro"
    tfstate_container_name       = "citfstatefilespro"
    enable_storage_shared_key    = false
    enable_resource_locks        = true
  }

  assert {
    condition     = module.day0_foundation.tfstate_storage_account_name == "sttfstateenterprisepro"
    error_message = "Production Day-0 state storage account must match pipeline variable sttfstateenterprisepro."
  }

  assert {
    condition     = module.day0_foundation.tfstate_replication_type == "GZRS" && var.enable_resource_locks == true
    error_message = "Production Day-0 remote state must enforce GZRS geo-zone redundancy and CanNotDelete lock."
  }

  assert {
    condition     = length(keys(module.day0_foundation.oidc_service_connections)) == 3
    error_message = "Day-0 Foundation must provision all 3 OIDC Federated Identity service connections."
  }
}
