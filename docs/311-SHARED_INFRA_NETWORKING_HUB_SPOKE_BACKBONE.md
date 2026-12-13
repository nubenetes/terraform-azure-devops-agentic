[⬅️ Previous: 221. Visualizations](221-TERRAFORM_VISUALIZATIONS_AND_DEPENDENCY_GRAPHS.md) | [🏠 Home](../README.md) | [➡️ Next: 312. DNS Ecosystem](312-NETWORKING_AND_DNS_ECOSYSTEM.md)

---

# 311. Hub-Spoke Backbone

---

##  Table of Contents

- [1. Architectural Blueprint: Symmetrical Hub-Spoke](#1-architectural-blueprint-symmetrical-hub-spoke)
    - [1.1 Key Principles:](#11-key-principles)
- [2. The Networking Hub (../Shared-Infra)](#2-the-networking-hub-shared-infra)
    - [2.1 Hub Components](#21-hub-components)
    - [2.2 Regional Naming Synergy](#22-regional-naming-synergy)
- [3. Spoke Connectivity and Isolation](#3-spoke-connectivity-and-isolation)
    - [3.1 VNet Peering](#31-vnet-peering)
    - [3.2 Private Endpoints (Private Link)](#32-private-endpoints-private-link)
- [4. DNS Orchestration: Private Resolver and Multi-Tier Resolution](#4-dns-orchestration-private-resolver-and-multi-tier-resolution)
    - [4.1 DNS Hierarchy](#41-dns-hierarchy)
    - [4.2 Implementation Detail](#42-implementation-detail)
- [5. Network Security: Forced Tunneling and Firewall Premium](#5-network-security-forced-tunneling-and-firewall-premium)
    - [5.1 Route Table Logic](#51-route-table-logic)
    - [5.2 Edge Security (WAF v2)](#52-edge-security-waf-v2)
- [6. Inventory of Networking Resources](#6-inventory-of-networking-resources)
- [7. Best Practices and Networking Roadmap](#7-best-practices-and-networking-roadmap)
    - [7.1 Modernization Path](#71-modernization-path)
- [8. Validated Reference Library (Official and Community)](#8-validated-reference-library-official-and-community)

---

## 1. Architectural Blueprint: Symmetrical Hub-Spoke

The ecosystem utilizes a **Symmetrical Hub-Spoke model** to achieve absolute environment isolation while centralizing security controls. The Hub acts as the single inspection point for all internet-bound traffic.

<details>
<summary><b>📊 Click to expand Diagram: Architectural Blueprint: Symmetrical Hub-Spoke</b></summary>

```mermaid
graph TD
    subgraph HUB [Hub: Shared-Infra]
        direction TB
        FW[Azure Firewall Premium]
        DNS_RES[Private DNS Resolver]
        VPN[VPN Gateway]
    end
    subgraph ENG_SPOKE [Engineering Spoke: App-Core ENG]
        direction TB
        VNET_E[VNet:<br/>vnet-appcore-dnedev]
        AKS_E[AKS Cluster]
        APP_E[App Services]
    end
    subgraph PRO_SPOKE [Production Spoke: App-Core PRO]
        direction TB
        VNET_P[VNet: vnet-appcore-nepro]
        AKS_P[AKS Cluster]
        APP_P[App Services]
        WAF[App Gateway WAF v2]
    end
    HUB <==> |Peering| VNET_E
    HUB <==> |Peering| VNET_P
    VNET_E -- "0.0.0.0/0 (UDR)" --> FW
    VNET_P -- "0.0.0.0/0 (UDR)" --> FW
```

</details>

### 1.1 Key Principles:
*   **Zero-Trust Egress**: No spoke can reach the internet directly. All traffic is subject to IDPS and TLS inspection at the Hub.
*   **Regional Autonomy**: Hubs are deployed per region (e.g., `northeurope`, `centralus`) to minimize latency and ensure regional sovereignty.

## 2. The Networking Hub (../Shared-Infra)

The Hub is the "Central Nervous System" of the region. It hosts the shared services required by all spokes.

### 2.1 Hub Components
*   **Virtual Network**: Foundational Regional Hub VNets (`vnet-hub-ne...` `10.100.0.0/22` and `vnet-hub-cus...` `10.101.0.0/22`) implemented in [`sharedinfra_hub_network_module`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/04-hub-vnet-and-nsg.tf), non-overlapping with the `10.10.0.0/24` app spokes and `10.240.0.0/16` AKS compute spoke.
*   **NAT Gateway and Opt-In Azure Firewall**: Deterministic outbound NAT Gateway (`enable_nat_gateway = true`) paired with opt-in `azurerm_firewall_policy` (`threat_intelligence_mode = "Deny"`) and multi-AZ `azurerm_firewall` (`enable_azure_firewall = false` FinOps default).
*   **Centralized Azure Private DNS Zones**: Hub-linked zones for Key Vault (`privatelink.vaultcore.azure.net`), Storage (`blob` and `file`), Web Apps (`azurewebsites.net`), Cosmos DB (`documents.azure.com`), and ACR (`azurecr.io`).

### 2.2 Regional Naming Synergy
Resource names are derived from the Logic Engine defined in `locals.tf`:
*   **Pattern**: `vnet-hub-${local.instance_environment}` and `nsg-hub-shared-${local.instance_environment}`
*   **Evidence**: [`Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/04-hub-vnet-and-nsg.tf`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/04-hub-vnet-and-nsg.tf).

## 3. Spoke Connectivity and Isolation

Spokes are isolated silos for specific workloads (e.g., `App-Core`, `App-Catalog`, `AKS`).

### 3.1 VNet Peering
Connectivity is established via opt-in **Virtual Network Peering** (`enable_hub_peering = true` wired to `module.hub_network_europe[0].hub_vnet_id`).
*   **Configuration**: `allow_forwarded_traffic = true` and `allow_virtual_network_access = true` on spokes (`App-Core`, `App-Catalog`, `AKS`) toward the regional Hub.
*   **Spoke Isolation**: Spokes are **not** peered with each other. All inter-spoke traffic traverses the Hub.

### 3.2 Private Endpoints (Private Link)
To ensure PaaS services never touch the public internet in Corp Landing Zone mode (`enable_private_endpoints = true`), spokes allocate dedicated `snet-pe-*` (`/27`) and `snet-webapps-*` (delegated to `Microsoft.Web/serverFarms`) subnets alongside NSGs:
*   **Implementation**: [`37-private-endpoints.tf`](../App-Core/terraform-manifests/modules/appcore_module/37-private-endpoints.tf) and [`21-private-endpoints.tf`](../App-Catalog/terraform-manifests/modules/appanalysis_module/21-private-endpoints.tf) provision Private Endpoints for Key Vaults, Storage (`blob`/`file`), and Web Apps.
*   **DNS Integration**: Bound dynamically to Hub `azurerm_private_dns_zone` resource IDs via `private_dns_zone_group`.

## 4. DNS Orchestration: Private Resolver and Multi-Tier Resolution

The project implements a complex multi-tier DNS resolution strategy to handle Cloud-Native and Hybrid workloads.

### 4.1 DNS Hierarchy
<details>
<summary><b>📊 Click to expand Diagram: DNS Hierarchy</b></summary>

```mermaid
graph LR
    subgraph "Public Internet"
        P_DNS[Public DNS:<br/>enterprise.com]
    end
    subgraph Azure_Hub ["Azure Hub (Shared-Infra)"]
        direction TB
        ZONE_APPS[Private Zone:<br/>apps.enterprise.com]
        ZONE_ENG[Private Zone:<br/>eng.enterprise.com]
        RESOLVER[Private DNS Resolver]
    end
    subgraph "Spokes"
        AKS_DNS[CoreDNS]
    end
    AKS_DNS --> RESOLVER
    RESOLVER --> ZONE_APPS
    RESOLVER --> ZONE_ENG
    ZONE_APPS -.->|Conditional Forward| P_DNS
```

</details>

### 4.2 Implementation Detail
Defined in [`06-dns.tf`](../Shared-Infra/terraform-manifests/modules/sharedinfra_dns_module/06-dns.tf):
*   **Resource**: `azurerm_dns_zone` and `azurerm_private_dns_zone`.
*   **Dynamic Linking**: Virtual Networks are programmatically linked to the corresponding DNS zones based on the environment tier (ENG vs PRO).

## 5. Network Security: Forced Tunneling and Firewall Premium

The "Crown Jewel" of the network security model is the implementation of **Forced Tunneling** via User Defined Routes (UDR).

### 5.1 Route Table Logic
Workload subnets are associated with a Route Table that redirects all non-local traffic to the Firewall.

```hcl
resource "azurerm_route_table" "force_tunneling" {
  name                          = "rt-force-fw-${local.instance_suffix}"
  route {
    name                   = "Firewall_Default"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip
  }
}
```

### 5.2 Edge Security (WAF v2)
For public-facing traffic, the **Application Gateway WAF v2** acts as the L7 entry point.
*   **TLS Termination**: Managed via Key Vault certificates.
*   **L7 Inspection**: OWASP 3.2 ruleset enabled in `Detection` or `Prevention` mode.

## 6. Inventory of Networking Resources

| Resource Type | Purpose | File Reference |
| :--- | :--- | :--- |
| `azurerm_virtual_network` | Regional Hub (`10.100.0.0/22`) and VNet peering. | [`04-hub-vnet-and-nsg.tf`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/04-hub-vnet-and-nsg.tf) |
| `azurerm_nat_gateway` | Deterministic Hub outbound connectivity. | [`05-nat-and-firewall.tf`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/05-nat-and-firewall.tf) |
| `azurerm_private_dns_zone` | Hub-hosted Private Link DNS zones. | [`06-private-dns-zones.tf`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/06-private-dns-zones.tf) |
| `azurerm_network_security_group` | Application Gateway (`65200-65535`) and internal NSGs. | [`05-vnet.tf`](../App-Core/terraform-manifests/modules/appcore_module/05-vnet.tf) |
| `azurerm_private_endpoint` | Zero-Trust Private Link endpoints. | [`37-private-endpoints.tf`](../App-Core/terraform-manifests/modules/appcore_module/37-private-endpoints.tf) |
| `azurerm_subnet` | Micro-segmentation (AKS, App, PE). | [`15-virtual-network.tf`](../AKS/terraform-manifests/modules/sharedinfra_aks_module/15-virtual-network.tf) |

## 7. Best Practices and Networking Roadmap

### 7.1 Modernization Path
1.  **Azure Virtual WAN (vWAN)**: Transition from manual Hub-Spoke to vWAN for global automated routing and improved SD-WAN integration.
2.  **Firewall Policy-as-Code**: Migrating from classic rules to `azurerm_firewall_policy` for centralized management across all regions.
3.  **DNS Private Resolver**: Full adoption of the managed resolver service to replace legacy VM-based forwarders.

---

## 8. Validated Reference Library (Official and Community)

*   **[Azure Networking Architecture Best Practices](https://github.com/Azure/azure-network-security)**
*   **[Terraform Provider: AzureRM Network](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network)**
*   **[Advanced DNS Resolution Strategies](https://dzone.com/refcardz/dns)**

---

[⬅️ Previous: 221. Visualizations](221-TERRAFORM_VISUALIZATIONS_AND_DEPENDENCY_GRAPHS.md) | [🏠 Home](../README.md) | [➡️ Next: 312. DNS Ecosystem](312-NETWORKING_AND_DNS_ECOSYSTEM.md)

---

*Technical Documentation: Shared Infrastructure: Networking Backbone and Hub-Spoke | Vision 2026 Architectural Guide*
