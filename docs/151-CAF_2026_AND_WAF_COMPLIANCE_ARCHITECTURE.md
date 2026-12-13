[⬅️ Previous: 141. Architecture Adoption and IPAM Guide](141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md) | [🏠 Home](../README.md) | [➡️ Next: 211. Module Design Patterns](211-TERRAFORM_MODULE_DESIGN_PATTERNS.md)

---

# 151. CAF and Azure WAF Compliance Architecture

---

## 📑 Table of Contents

- [1. Strategic Overview and Compliance Model](#1-strategic-overview-and-compliance-model)
    - [1.1 Custom In-House Module Sovereignty](#11-custom-in-house-module-sovereignty)
- [2. Cloud Adoption Framework Governance Plane](#2-cloud-adoption-framework-governance-plane)
    - [2.1 Enterprise-Scale Management Group Hierarchy](#21-enterprise-scale-management-group-hierarchy)
    - [2.2 Policy-as-Code Guardrails and Sovereignty](#22-policy-as-code-guardrails-and-sovereignty)
- [3. Hub-Spoke Connectivity and Private Link Topology](#3-hub-spoke-connectivity-and-private-link-topology)
    - [3.1 Symmetrical Hub-Spoke and Private Endpoints Diagram](#31-symmetrical-hub-spoke-and-private-endpoints-diagram)
    - [3.2 Micro-Segmentation and Application Gateway NSGs](#32-micro-segmentation-and-application-gateway-nsgs)
- [4. Azure Well-Architected Framework Five-Pillar Alignment](#4-azure-well-architected-framework-five-pillar-alignment)
    - [4.1 Reliability and Multi-AZ Resilience](#41-reliability-and-multi-az-resilience)
    - [4.2 Security and L7 Application Gateway WAF Policy](#42-security-and-l7-application-gateway-waf-policy)
    - [4.3 Cost Optimization and Performance Efficiency](#43-cost-optimization-and-performance-efficiency)
    - [4.4 Operational Excellence and Continuous Verification](#44-operational-excellence-and-continuous-verification)
- [5. Feature-Flag Operating Modes Matrix](#5-feature-flag-operating-modes-matrix)
- [6. Control-to-Code Traceability Inventory](#6-control-to-code-traceability-inventory)
- [7. Validated Reference Library (Official and Community)](#7-validated-reference-library-official-and-community)

---

## 1. Strategic Overview and Compliance Model

This manual documents the **Microsoft Cloud Adoption Framework (CAF)** and **Azure Well-Architected Framework (WAF)** compliance architecture implemented across all infrastructure stacks in this agentic repository. Rather than rewriting the codebase from scratch or replacing domain-specific Terraform modules with external registry wrappers, compliance elevation is achieved through modular additive extensions, parameterized hardening toggles, and non-overlapping IP Address Management (IPAM).

### 1.1 Custom In-House Module Sovereignty

External **Azure Verified Modules (AVM)** are intentionally excluded across all layers. Retaining custom local composite modules (`./modules/*`) preserves complete transparency, avoids opaque remote version upgrades, guarantees seamless compatibility with the branch/region DRY `locals.tf` engine, and keeps multi-tenant loops (`for_each = toset(var.client_names)`) intact without registry abstraction leaks.

## 2. Cloud Adoption Framework Governance Plane

The [`Platform-Governance/`](../Platform-Governance/) stack introduces the Tier-0 CAF Enterprise-Scale control plane using [`caf_management_groups_module`](../Platform-Governance/terraform-manifests/modules/caf_management_groups_module/03-management-groups.tf).

### 2.1 Enterprise-Scale Management Group Hierarchy

<details>
<summary><b>📊 Click to expand Diagram: CAF Enterprise-Scale Management Group Hierarchy</b></summary>

```mermaid
flowchart TB
    Root["Tenant Root Group<br/>(Entra Tenant ID)"] --> IntRoot["mg-caf-root<br/>(Intermediate Root)"]
    IntRoot --> Platform["mg-caf-platform<br/>(Platform Services)"]
    IntRoot --> LZ["mg-caf-landingzones<br/>(Application Workloads)"]
    IntRoot --> Sandbox["mg-caf-sandbox<br/>(Experimentation)"]
    IntRoot --> Decom["mg-caf-decom<br/>(Decommissioned)"]
    Platform --> Id["mg-caf-identity<br/>(Entra ID & RBAC)"]
    Platform --> Mgmt["mg-caf-management<br/>(Defender & Logs)"]
    Platform --> Conn["mg-caf-connectivity<br/>(Regional Hub VNets)"]
    LZ --> Corp["mg-caf-lz-corp<br/>(Private Link Mode)"]
    LZ --> Online["mg-caf-lz-online<br/>(WAF Edge Mode)"]
```

</details>

### 2.2 Policy-as-Code Guardrails and Sovereignty

Declared in [`04-policy-assignments.tf`](../Platform-Governance/terraform-manifests/modules/caf_management_groups_module/04-policy-assignments.tf), five Microsoft built-in Azure Policy definitions and initiatives are bound directly to Management Group scopes:

*   **Allowed Azure Locations** (`caf-allowed-locations`): Enforces data residency across approved Hub-Spoke regions (`northeurope`, `westeurope`, `centralus`, `eastus2`).
*   **Microsoft Cloud Security Benchmark (MCSB)** (`caf-mcsb-baseline`): Audits and governs security controls across all child subscriptions under `mg-caf-root` with a `SystemAssigned` managed identity.
*   **Mandatory FinOps Tagging** (`caf-req-rg-env-tag`): Enforces the `Environment` tag across every Resource Group created inside Landing Zones.
*   **Storage HTTPS Enforcement** (`caf-sa-https-only`): Denies non-TLS storage transfer at creation time across Landing Zones.
*   **Key Vault Purge Protection Audit** (`caf-kv-purge-protect`): Audits deletion protection posture across Corporate Landing Zones.

Subscription associations remain safely toggleable via `enable_subscription_associations` (`false` in `develop`, `true` in `main`), enabling non-destructive offline planning while supporting multi-subscription enterprise onboarding.

## 3. Hub-Spoke Connectivity and Private Link Topology

Hub networking is orchestrated inside [`sharedinfra_hub_network_module`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/04-hub-vnet-and-nsg.tf) using strictly non-overlapping Hub CIDRs (`10.100.0.0/22` in North Europe and `10.101.0.0/22` in Central US).

### 3.1 Symmetrical Hub-Spoke and Private Endpoints Diagram

<details>
<summary><b>📊 Click to expand Diagram: Hub-Spoke Connectivity and Private Link Data Flow</b></summary>

```mermaid
flowchart LR
    Internet(["Public Internet"]) -->|HTTPS TLS 1.2+| AGW["App Gateway WAF v2<br/>(DRS 2.1 & BotMgr)"]
    subgraph HubVNet ["Regional Hub (10.100.0.0/22)"]
        AFW["Azure Firewall /<br/>NAT Gateway"]
        PDNS["Central Private DNS<br/>(6 PrivateLink Zones)"]
    end
    subgraph SpokeApp ["App-Core & Catalog Spokes (10.10.0.0/24)"]
        AGW -->|VNet Routing| WebApps["Linux Web Apps<br/>(VNet Integrated)"]
        WebApps -->|Private Link| PE["Private Endpoints<br/>(snet-pe /27)"]
    end
    subgraph SpokeAKS ["AKS Compute Spoke (10.240.0.0/16)"]
        AKS["Multi-AZ AKS<br/>(Cilium eBPF)"]
    end
    SpokeApp <-->|Opt-In Peering| HubVNet
    SpokeAKS <-->|Opt-In Peering| HubVNet
    AKS -->|UDR 0.0.0.0/0| AFW
    PE -.->|DNS Resolution| PDNS
```

</details>

### 3.2 Micro-Segmentation and Application Gateway NSGs

Every workload and platform subnet enforces explicit `azurerm_network_security_group` rules:

*   **Application Gateway Subnets (`App-Core` and `App-Catalog`)**: Explicitly allow Azure control-plane health and management ports (`GatewayManager` TCP `65200-65535`), `AzureLoadBalancer`, and ports `443`/`80`, preventing deployment failures caused by overly broad deny rules.
*   **Internal Workloads, Private Endpoints, and WebApp Delegation Subnets**: Restrict inbound connectivity to `VirtualNetwork` while denying raw `Internet` ingress.
*   **AKS Data-Plane Nodes Subnet**: Isolates node pools inside `nsg-aks-nodes-*` and supports opt-in forced tunneling (`enable_forced_tunneling`) via Hub Azure Firewall.

## 4. Azure Well-Architected Framework Five-Pillar Alignment

### 4.1 Reliability and Multi-AZ Resilience

*   **3-Zone High Availability**: Default `availability_zones = ["1", "2", "3"]` spans all AKS system and user node pools, Application Gateway v2 instances, Public IPs, and optional Hub Azure Firewall deployments.
*   **Storage Geo-Zone Redundancy**: Production `pro-mainbranch.tfvars` in `App-Core` uses `"GZRS"`, combining synchronous 3-zone replication with asynchronous cross-region geo-redundancy.
*   **Soft-Delete and Versioning**: Storage Accounts enable blob versioning, change feed, and 14-day soft delete for both blobs and containers; Key Vaults enforce 90-day soft-delete retention and mandatory production purge protection.

### 4.2 Security and L7 Application Gateway WAF Policy

*   **Decoupled WAF Policy v2**: Legacy inline `waf_configuration` blocks in `App-Core` ([`21-app-gateway.tf`](../App-Core/terraform-manifests/modules/appcore_module/21-app-gateway.tf)) and `App-Catalog` ([`12-app-gateway.tf`](../App-Catalog/terraform-manifests/modules/appanalysis_module/12-app-gateway.tf)) have been replaced with dedicated `azurerm_web_application_firewall_policy` resources enforcing `Prevention` mode, **`Microsoft_DefaultRuleSet` 2.1**, **`Microsoft_BotManagerRuleSet` 1.0**, request body inspection (128 KB limit), custom HTTP method blocking (`TRACE`/`TRACK`), and `AppGwSslPolicy20220101S` TLS hardening.
*   **Identity and RBAC Isolation**: AKS sets `local_account_disabled = true`, Workload Identity (`oidc_issuer_enabled = true`), and Cilium eBPF `network_data_plane` + `network_policy`. Client Key Vaults retain Compound Identity support while offering an `enable_client_keyvault_rbac` toggle for pure Azure RBAC.
*   **Microsoft Defender for Cloud**: Pricing tiers in `Shared-Infra` dynamically elevate from `Free` in Engineering to `Standard` in Production.

### 4.3 Cost Optimization and Performance Efficiency

*   **Premium v3 App Service Plans**: Default SKUs upgraded from legacy `P1v2`/`P2v2` to `P1v3`/`P2v3`, delivering superior memory-to-vCPU performance and Reserved Instance / Savings Plan eligibility alongside optional `enable_app_service_zone_balancing`.
*   **FinOps Feature Gates**: Azure Firewall (`enable_azure_firewall = false`) and AKS `Standard` uptime SLA (`aks_sku_tier` auto-tiered by environment) prevent unnecessary sandbox spend in `develop` while scaling cleanly for Production.

### 4.4 Operational Excellence and Continuous Verification

All stacks integrate native Terraform `check` blocks, native `terraform test` (`mock_provider`) compliance suites, and automated `TFLint`, `Checkov`, and `Trivy` scans documented in [`413-END_TO_END_PIPELINE_SEQUENCE_AND_COMPLIANCE_GATES.md`](./413-END_TO_END_PIPELINE_SEQUENCE_AND_COMPLIANCE_GATES.md).

## 5. Feature-Flag Operating Modes Matrix

| Compliance Control | Variable / Flag | Default (PoC Safe Mode) | Hardened Corp Landing Zone Mode |
| :--- | :--- | :--- | :--- |
| **WAF v2 Rule Engine** | `waf_policy_mode`, `waf_drs_version` | `Prevention`, `DRS 2.1` | `Prevention`, `DRS 2.1`, `BotMgr 1.0` |
| **Multi-AZ Spread** | `availability_zones` | `["1", "2", "3"]` | `["1", "2", "3"]` |
| **AKS Local Accounts** | `aks_local_account_disabled` | `true` (Entra ID only) | `true` (Entra ID only) |
| **AKS eBPF Data Plane** | `aks_network_data_plane`, `aks_network_policy` | `cilium` / `cilium` | `cilium` / `cilium` (or `overlay`) |
| **Hub VNet and Private DNS** | `enable_hub_network`, `enable_private_dns_zones` | `true` / `true` | `true` / `true` |
| **Hub Azure Firewall** | `enable_azure_firewall`, `enable_forced_tunneling` | `false` (NAT Gateway active) | `true` (`Standard` or `Premium`) |
| **Spoke Hub Peering** | `enable_hub_peering` | `false` (standalone spoke) | `true` (wired to Hub output ID) |
| **Private Link Lockdown** | `enable_private_endpoints` | `false` (hosted runner safe) | `true` (private KV, Storage, WebApps) |
| **MG Subscription Attach** | `enable_subscription_associations` | `false` (`develop`) | `true` (`main` enterprise tenant) |
| **Key Vault Client RBAC** | `enable_client_keyvault_rbac` | `false` (Compound Identity) | `true` (Pure Azure RBAC when no OBO) |

## 6. Control-to-Code Traceability Inventory

| CAF / WAF Domain | Implemented Capability | Primary Source Evidence |
| :--- | :--- | :--- |
| **CAF Govern** | Management Group Tree and Policies | [`Platform-Governance/modules/caf_management_groups_module`](../Platform-Governance/terraform-manifests/modules/caf_management_groups_module/03-management-groups.tf) |
| **CAF Network Hub** | Regional Hub, NAT Gateway, Firewall, Private DNS | [`Shared-Infra/modules/sharedinfra_hub_network_module`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/04-hub-vnet-and-nsg.tf) |
| **CAF Security Posture** | Environment-Tiered Defender for Cloud | [`05-microsoft-defender.tf`](../Shared-Infra/terraform-manifests/modules/sharedinfra_microsoft_defender_cloud/05-microsoft-defender.tf) |
| **WAF L7 Edge** | Decoupled WAF Policy DRS 2.1 and Bot Manager | [`App-Core/21-app-gateway.tf`](../App-Core/terraform-manifests/modules/appcore_module/21-app-gateway.tf) |
| **WAF L7 Catalog Edge** | Per-Tenant WAF Policy and Predefined TLS Policy | [`App-Catalog/12-app-gateway.tf`](../App-Catalog/terraform-manifests/modules/appanalysis_module/12-app-gateway.tf) |
| **WAF Compute Security** | Multi-AZ AKS, Cilium eBPF, Entra RBAC, Defender | [`AKS/06-aks-cluster.tf`](../AKS/terraform-manifests/modules/sharedinfra_aks_module/06-aks-cluster.tf) |
| **WAF Data Protection** | Blob Versioning, Soft Delete, 90-Day KV, Private Link | [`App-Core/37-private-endpoints.tf`](../App-Core/terraform-manifests/modules/appcore_module/37-private-endpoints.tf) |
| **WAF Lifecycle Safety** | Conditional `purge_soft_delete_on_destroy` | [`App-Core/providers.tf`](../App-Core/terraform-manifests/providers.tf) |

---

## 7. Validated Reference Library (Official and Community)

- **[Microsoft Cloud Adoption Framework for Azure](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/)**
- **[Azure Landing Zone Architecture](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/)**
- **[Microsoft Azure Well-Architected Framework](https://learn.microsoft.com/en-us/azure/well-architected/)**
- **[Azure Web Application Firewall Default Rule Set (DRS 2.1)](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/application-gateway-crs-rulegroups-rules)**
- **[Azure Kubernetes Service Network Plane with Cilium](https://learn.microsoft.com/en-us/azure/aks/azure-cni-powered-by-cilium)**
- **[HashiCorp Terraform Testing Framework](https://developer.hashicorp.com/terraform/language/tests)**

---

[⬅️ Previous: 141. Architecture Adoption and IPAM Guide](141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md) | [🏠 Home](../README.md) | [➡️ Next: 211. Module Design Patterns](211-TERRAFORM_MODULE_DESIGN_PATTERNS.md)

---

*Technical Documentation: CAF and Azure WAF Compliance Architecture | Vision 2026 Architectural Guide*
