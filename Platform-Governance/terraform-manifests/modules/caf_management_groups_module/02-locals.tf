locals {
  prefix = "${var.mg_prefix}-${var.environment_suffix}"

  mg_names = {
    root                  = "mg-${local.prefix}-root"
    platform              = "mg-${local.prefix}-platform"
    platform_identity     = "mg-${local.prefix}-identity"
    platform_management   = "mg-${local.prefix}-management"
    platform_connectivity = "mg-${local.prefix}-connectivity"
    landing_zones         = "mg-${local.prefix}-landingzones"
    lz_corp               = "mg-${local.prefix}-lz-corp"
    lz_online             = "mg-${local.prefix}-lz-online"
    lz_ai                 = "mg-${local.prefix}-lz-ai"
    sandbox               = "mg-${local.prefix}-sandbox"
    decommissioned        = "mg-${local.prefix}-decom"
  }
}
