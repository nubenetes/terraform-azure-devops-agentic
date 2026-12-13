locals {
  environment_suffix = var.gitbranch == "main" ? var.environment : "d${var.environment}"
  effective_parent_mg_id = (
    var.parent_management_group_id != ""
    ? var.parent_management_group_id
    : "/providers/Microsoft.Management/managementGroups/${var.aad_tenant_id}"
  )
}
