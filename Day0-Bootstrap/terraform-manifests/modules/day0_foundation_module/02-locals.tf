locals {
  gitbranch_prefix    = var.gitbranch != "main" ? "d" : ""
  instance_env        = "${local.gitbranch_prefix}${var.environment}"
  replication_type    = var.environment == "pro" ? "GZRS" : "ZRS"
  oidc_issuer_url     = "https://vstoken.dev.azure.com/${var.azdo_organization_guid}"
  shared_key_fallback = var.enable_storage_shared_key

  tags = {
    Project             = "GitOps Azure DevOps Terraform"
    Product             = "day0-foundation-bootstrap"
    Environment         = local.instance_env
    Architecture        = "CAF-Dec-2026-Day0"
    Department          = "R&D"
    Team                = "Platform SRE & Cloud Governance"
    CostCentre          = "C1234"
    WorkloadName        = "Terraform-Remote-State-And-OIDC"
    BusinessCriticality = var.environment == "pro" ? "MissionCritical" : "DevTest"
    DataClassification  = "Confidential"
    OpsCommitment       = "PlatformSRE"
  }
}
