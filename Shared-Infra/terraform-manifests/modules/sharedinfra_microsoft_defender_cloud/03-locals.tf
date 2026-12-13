# Since these variables are re-used - a locals block makes this more maintainable
locals {
  tags = {
    Project             = "GitOps Azure DevOps Terraform"
    Product             = "${var.Enterprise_product}"
    Environment         = "${local.environment}"
    Department          = "R&D"
    Team                = "System Architecture and Cloud Operations"
    CostCentre          = "C1234" # Example
    WorkloadName        = "Platform-Management"
    BusinessCriticality = var.environment == "pro" ? "MissionCritical" : "DevTest"
    OpsCommitment       = "PlatformSRE"
  }
  gitbranch           = (var.gitbranch != "main") ? "d" : "" # d = develop branch , "" = main branch
  location            = lower("${var.location}")
  resource_group_name = "${var.rg_prefix}-${var.Enterprise_product}-${local.gitbranch}${var.environment}"
  environment         = "${local.gitbranch}${var.environment}"
  effective_defender_tier = (
    var.defender_pricing_tier != ""
    ? var.defender_pricing_tier
    : (var.environment == "pro" ? "Standard" : "Free")
  )
  # environment_with_location_code  = "${local.gitbranch}${var.location_code}${var.environment}"
}
