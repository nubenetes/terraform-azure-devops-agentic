locals {
  gitbranch            = (var.gitbranch != "main") ? "d" : ""
  location             = lower(var.location)
  instance_environment = "${local.gitbranch}${var.location_code}${var.environment}"
  resource_group_name  = "${var.rg_prefix}-${var.Enterprise_product}-${local.instance_environment}"

  firewall_subnet_cidr          = cidrsubnet(var.hub_vnet_cidr, 4, 0) # /26
  bastion_subnet_cidr           = cidrsubnet(var.hub_vnet_cidr, 4, 1) # /26
  shared_services_subnet_cidr   = cidrsubnet(var.hub_vnet_cidr, 2, 1) # /24
  private_endpoints_subnet_cidr = cidrsubnet(var.hub_vnet_cidr, 2, 2) # /24

  tags = {
    Project             = "GitOps Azure DevOps Terraform"
    Product             = var.Enterprise_product
    Environment         = local.instance_environment
    Architecture        = "CAF-2026-Hub-Spoke"
    Department          = "R&D"
    Team                = "System Architecture and Cloud Operations"
    CostCentre          = "C1234"
    WorkloadName        = "Platform-Connectivity-Hub"
    BusinessCriticality = var.environment == "pro" ? "MissionCritical" : "DevTest"
    OpsCommitment       = "PlatformSRE"
  }
}
