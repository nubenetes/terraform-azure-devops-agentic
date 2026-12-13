locals {
  gitbranch            = (var.gitbranch != "main") ? "d" : ""
  location             = lower(var.location)
  instance_environment = "${local.gitbranch}${var.location_code}${var.environment}"
  instance_name        = "${var.enterprise_product}-${local.instance_environment}"
  resource_group_name  = "${var.rg_prefix}-${local.instance_name}"
  dns_zone             = "${var.dns_child_zone}.${var.dns_parent_zone}"
  env_generator        = (var.environment != "pro") ? var.environment : ""
  appcore_fqdn         = "${var.dns_prefix}${local.gitbranch}${var.dns_location_code}${local.env_generator}.${local.dns_zone}"

  tags = {
    Project     = "GitOps Azure DevOps Terraform (CosmosDB PoC)"
    Product     = var.enterprise_product
    Environment = "${local.gitbranch}${var.environment}"
    Department  = "R&D"
    Team        = "System Architecture and Cloud Operations"
  }
}
