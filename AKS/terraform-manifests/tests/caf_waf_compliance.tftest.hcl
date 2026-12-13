mock_provider "azurerm" {
  alias = "manualinfra"
}
mock_provider "azurerm" {
  alias = "europe"
}
mock_provider "azurerm" {
  alias = "us"
}
mock_provider "azuread" {}
mock_provider "random" {}

override_data {
  target = module.europe_aks[0].data.azurerm_subscription.current
  values = {
    id              = "/subscriptions/00000000-0000-0000-0000-000000000000"
    subscription_id = "00000000-0000-0000-0000-000000000000"
    tenant_id       = "00000000-0000-0000-0000-000000000000"
  }
}

override_data {
  target = module.europe_aks[0].data.azuread_client_config.current
  values = {
    object_id = "00000000-0000-0000-0000-000000000010"
    tenant_id = "00000000-0000-0000-0000-000000000000"
  }
}

override_data {
  target = module.europe_aks[0].data.azuread_user.group_owner
  values = {
    object_id = "00000000-0000-0000-0000-000000000011"
  }
}

override_data {
  target = module.europe_aks[0].data.azurerm_dns_zone.my_dns
  values = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-sharedinfra-dns-eng/providers/Microsoft.Network/dnsZones/eng.enterprise.com"
  }
}

override_resource {
  target          = module.europe_aks[0].azurerm_kubernetes_cluster.aks_cluster
  override_during = plan
  values = {
    id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-sharedinfra-aks-nepro/providers/Microsoft.ContainerService/managedClusters/aks-nepro"
    kubelet_identity = {
      object_id                 = "00000000-0000-0000-0000-000000000020"
      client_id                 = "00000000-0000-0000-0000-000000000021"
      user_assigned_identity_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks/providers/Microsoft.ManagedIdentity/userAssignedIdentities/kubelet"
    }
    web_app_routing = {
      dns_zone_ids = ["/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-sharedinfra-dns-eng/providers/Microsoft.Network/dnsZones/eng.enterprise.com"]
      web_app_routing_identity = [{
        object_id                 = "00000000-0000-0000-0000-000000000022"
        client_id                 = "00000000-0000-0000-0000-000000000023"
        user_assigned_identity_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-aks/providers/Microsoft.ManagedIdentity/userAssignedIdentities/war"
      }]
    }
  }
}

run "verify_aks_waf_security_and_multiaz_pro" {
  command = plan

  variables {
    environment          = "pro"
    gitbranch            = "main"
    deploy_Europe        = "true"
    deploy_United_States = "false"
    enable_aks_defender  = true
  }

  assert {
    condition     = module.europe_aks[0].aks_cluster_name == "aks-nepro"
    error_message = "Production Europe AKS cluster name must follow aks-nepro convention."
  }

  assert {
    condition     = var.aks_local_account_disabled == true
    error_message = "AKS local accounts must default to disabled (WAF 2026 Security Pillar)."
  }

  assert {
    condition     = var.aks_network_data_plane == "cilium" && var.aks_network_policy == "cilium"
    error_message = "AKS cluster must default to Cilium eBPF network data plane and policy."
  }

  assert {
    condition     = length(var.availability_zones) == 3 && contains(var.availability_zones, "3")
    error_message = "AKS node pools must span 3 Availability Zones by default for WAF Reliability."
  }

  assert {
    condition     = var.aks_vnet_cidr == "10.240.0.0/16" && var.aks_service_cidr == "10.0.0.0/19"
    error_message = "AKS IPAM must maintain non-overlapping VNet and Kubernetes service CIDRs."
  }

  assert {
    condition     = var.enable_diagnostic_settings == true && var.enable_amba_alerts == true && var.enable_finops_budgets == true
    error_message = "AKS must enable control-plane diagnostics, AMBA alerts, and FinOps budgets by default."
  }
}

run "verify_aks_cni_overlay_mode" {
  command = plan

  variables {
    environment             = "eng"
    gitbranch               = "develop"
    deploy_Europe           = "true"
    deploy_United_States    = "false"
    aks_network_plugin_mode = "overlay"
  }

  assert {
    condition     = var.aks_network_plugin_mode == "overlay"
    error_message = "AKS CNI Overlay mode toggle must validate cleanly."
  }
}
