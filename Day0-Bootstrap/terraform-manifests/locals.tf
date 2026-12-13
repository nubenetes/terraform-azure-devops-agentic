locals {
  gitbranch_prefix    = var.gitbranch != "main" ? "d" : ""
  instance_env_suffix = "${local.gitbranch_prefix}${var.environment}"

  effective_rg_name = (
    var.tfstate_resource_group_name != ""
    ? var.tfstate_resource_group_name
    : (var.environment == "pro" && var.gitbranch == "main" ? "rg-azuredevops-pro" : "rg-azuredevops-${local.instance_env_suffix}")
  )

  effective_sa_name = (
    var.tfstate_storage_account_name != ""
    ? var.tfstate_storage_account_name
    : (var.environment == "pro" && var.gitbranch == "main" ? "sttfstateenterprisepro" : "sttfstateent${local.instance_env_suffix}")
  )
}
