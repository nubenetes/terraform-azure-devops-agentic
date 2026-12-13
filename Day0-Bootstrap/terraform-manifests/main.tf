################################################################################
# Day-0 Foundation Bootstrap Stack (Custom In-House Module - Zero AVM)
# Provisions Zero-Trust Remote Terraform State Storage & Azure DevOps OIDC FICs
################################################################################

module "day0_foundation" {
  source = "./modules/day0_foundation_module"

  location                     = var.location
  environment                  = var.environment
  gitbranch                    = var.gitbranch
  tfstate_resource_group_name  = local.effective_rg_name
  tfstate_storage_account_name = local.effective_sa_name
  tfstate_container_name       = var.tfstate_container_name
  enable_storage_shared_key    = var.enable_storage_shared_key
  enable_resource_locks        = var.enable_resource_locks
  azdo_organization_name       = var.azdo_organization_name
  azdo_organization_guid       = var.azdo_organization_guid
  azdo_project_name            = var.azdo_project_name
  azdo_service_connections     = var.azdo_service_connections
}

check "day0_foundation_integrity" {
  assert {
    condition = (
      module.day0_foundation.tfstate_storage_account_name != "" &&
      length(module.day0_foundation.oidc_service_connections) >= 3
    )
    error_message = "Day-0 Foundation must declare remote tfstate storage and all 3 core OIDC service connections."
  }
}
