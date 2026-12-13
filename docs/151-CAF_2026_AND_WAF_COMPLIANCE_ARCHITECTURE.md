[⬅️ Previous: 141. Architecture Adoption and IPAM Guide](141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md) | [🏠 Home](../README.md) | [➡️ Next: 211. Module Design Patterns](211-TERRAFORM_MODULE_DESIGN_PATTERNS.md)

---

# 151. CAF and Azure Well-Architected Compliance Architecture

---

## 📑 Table of Contents

- [1. Strategic Overview and Compliance Model](#1-strategic-overview-and-compliance-model)
    - [1.1 Custom In-House Module Sovereignty](#11-custom-in-house-module-sovereignty)
    - [1.2 Disambiguating Azure Well-Architected Framework and Web Application Firewall](#12-disambiguating-azure-well-architected-framework-and-web-application-firewall)
- [2. Cloud Adoption Framework December 2026 Governance Plane](#2-cloud-adoption-framework-december-2026-governance-plane)
    - [2.1 Enterprise-Scale Management Group Hierarchy](#21-enterprise-scale-management-group-hierarchy)
    - [2.2 Policy-as-Code Guardrails and FinOps Attribution](#22-policy-as-code-guardrails-and-finops-attribution)
- [3. Hub-Spoke Connectivity and Private Link Topology](#3-hub-spoke-connectivity-and-private-link-topology)
    - [3.1 Symmetrical Hub-Spoke and Private Endpoints Diagram](#31-symmetrical-hub-spoke-and-private-endpoints-diagram)
    - [3.2 Micro-Segmentation and Application Gateway NSGs](#32-micro-segmentation-and-application-gateway-nsgs)
- [4. Azure Well-Architected Framework Five-Pillar Alignment](#4-azure-well-architected-framework-five-pillar-alignment)
    - [4.1 Reliability Pillar: Multi-AZ, GZRS, Backup, and Resource Locks](#41-reliability-pillar-multi-az-gzrs-backup-and-resource-locks)
    - [4.2 Security Pillar: Zero Trust, Defender for ARM, and L7 Edge WAF v2](#42-security-pillar-zero-trust-defender-for-arm-and-l7-edge-waf-v2)
    - [4.3 Cost Optimization Pillar: FinOps Budgets, Tag Inheritance, and Tiering](#43-cost-optimization-pillar-finops-budgets-tag-inheritance-and-tiering)
    - [4.4 Operational Excellence Pillar: Diagnostic Settings, AMBA Alerts, and Native Tests](#44-operational-excellence-pillar-diagnostic-settings-amba-alerts-and-native-tests)
    - [4.5 Performance Efficiency Pillar: Capacity Resilience Autoscaling and Cilium eBPF](#45-performance-efficiency-pillar-capacity-resilience-autoscaling-and-cilium-ebpf)
- [5. Feature-Flag Operating Modes Matrix](#5-feature-flag-operating-modes-matrix)
- [6. Control-to-Code Traceability Inventory](#6-control-to-code-traceability-inventory)
- [7. Validated Reference Library (Official and Community)](#7-validated-reference-library-official-and-community)

---

## 1. Strategic Overview and Compliance Model

This manual documents the **Microsoft Cloud Adoption Framework (CAF, December 2026)** and **Microsoft Azure Well-Architected Framework (WAF, December 2026)** compliance architecture implemented across all infrastructure tiers in this agentic repository. Rather than replacing domain-specific Terraform code with external wrappers, compliance elevation is achieved through modular additive extensions, parameterized hardening toggles, non-overlapping IP Address Management (IPAM), FinOps governance, AMBA observability, and capacity-resilient autoscaling.

### 1.1 Custom In-House Module Sovereignty

External **Azure Verified Modules (AVM)** are intentionally excluded across all layers. Retaining custom local composite modules (`./modules/*`) preserves complete transparency, avoids opaque remote version upgrades, guarantees seamless compatibility with the branch/region DRY `locals.tf` engine, and keeps multi-tenant loops (`for_each = toset(var.client_names)`) intact without registry abstraction leaks.

### 1.2 Disambiguating Azure Well-Architected Framework and Web Application Firewall

Both acronyms share the **WAF** abbreviation in Microsoft Azure engineering, and both are implemented end-to-end across this repository:

*   **Azure Well-Architected Framework (5 Pillars — December 2026)**: Workload-level architectural quality across **Reliability**, **Security**, **Cost Optimization (FinOps)**, **Operational Excellence (AMBA and Diagnostics)**, and **Performance Efficiency (Capacity Resilience and Throttling)**.
*   **Azure Web Application Firewall (WAF v2)**: Layer-7 application edge inspection via standalone `azurerm_web_application_firewall_policy` (`DRS 2.1`, `BotManager 1.0`, `Prevention` mode) attached to Azure Application Gateway v2.

## 2. Cloud Adoption Framework December 2026 Governance Plane

The [`Platform-Governance/`](../Platform-Governance/) stack implements the Tier-0 CAF December 2026 Enterprise-Scale control plane using [`caf_management_groups_module`](../Platform-Governance/terraform-manifests/modules/caf_management_groups_module/03-management-groups.tf), aligned with Microsoft's modernized **Workload Landing Zones** and dedicated **AI Landing Zone** taxonomy.

### 2.1 Enterprise-Scale Management Group Hierarchy

<details>
<summary><b>📊 Click to expand Diagram: CAF Dec 2026 Management Group Hierarchy</b></summary>

```mermaid
flowchart TB
    Root["Tenant Root Group<br/>(Entra Tenant ID)"] --> IntRoot["mg-caf-root<br/>(Intermediate Root)"]
    IntRoot --> Platform["mg-caf-platform<br/>(Platform Services)"]
    IntRoot --> LZ["mg-caf-landingzones<br/>(Workload LZs)"]
    IntRoot --> Sandbox["mg-caf-sandbox<br/>(Experimentation)"]
    IntRoot --> Decom["mg-caf-decom<br/>(Decommissioned)"]
    Platform --> Id["mg-caf-identity<br/>(Entra ID & RBAC)"]
    Platform --> Mgmt["mg-caf-management<br/>(Defender & FinOps)"]
    Platform --> Conn["mg-caf-connectivity<br/>(Regional Hub VNets)"]
    LZ --> Corp["mg-caf-lz-corp<br/>(Private Hub-Spoke)"]
    LZ --> Online["mg-caf-lz-online<br/>(Edge WAF v2 Mode)"]
    LZ --> AILZ["mg-caf-lz-ai<br/>(AI & Data Workloads)"]
```

</details>

### 2.2 Policy-as-Code Guardrails and FinOps Attribution

Declared in [`04-policy-assignments.tf`](../Platform-Governance/terraform-manifests/modules/caf_management_groups_module/04-policy-assignments.tf), nine Microsoft built-in Azure Policy definitions and initiatives are bound directly to Management Group scopes (keeping every assignment name `<= 24` characters):

*   **Allowed Azure Locations** (`caf-allowed-locations` at `mg-caf-root`): Restricts deployments to approved multi-region Hub-Spoke regions (`northeurope`, `westeurope`, `centralus`, `eastus2`).
*   **Microsoft Cloud Security Benchmark (MCSB)** (`caf-mcsb-baseline` at `mg-caf-root`): Continuously audits MCSB security posture using a `SystemAssigned` managed identity.
*   **Mandatory FinOps Tags (`Environment` and `CostCentre`)** (`caf-req-rg-env-tag`, `caf-req-rg-cost-tag` at `mg-caf-landingzones`): Requires FinOps billing and lifecycle tags at Resource Group creation time.
*   **Automated FinOps Tag Inheritance** (`caf-inh-cost-tag` at `mg-caf-landingzones`): Uses the Azure Policy `Modify` effect with a `SystemAssigned` managed identity to automatically propagate `CostCentre` from parent Resource Groups to child resources.
*   **Storage HTTPS Enforcement** (`caf-sa-https-only` at `mg-caf-landingzones`): Denies unencrypted HTTP storage provisioning across all Workload Landing Zones.
*   **Corp Private Isolation Guardrails** (`caf-corp-no-pip`, `caf-corp-sa-nopub`, `caf-kv-purge-protect` at `mg-caf-lz-corp`): Blocks Public IPs on NICs inside Corporate Workload Landing Zones, audits disabled storage public network access in favor of Private Link, and audits Key Vault purge protection.

Subscription associations remain safely toggleable via `enable_subscription_associations` (`false` in `develop`, `true` in `main`), including dedicated placement for Platform Management, Connectivity, Identity, Engineering, Production, and AI Workload subscriptions.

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

*   **Application Gateway Subnets (`App-Core` and `App-Catalog`)**: Explicitly allow Azure control-plane health and management ports (`GatewayManager` TCP `65200-65535`), `AzureLoadBalancer`, and ports `443`/`80`.
*   **Internal Workloads, Private Endpoints, and WebApp Delegation Subnets**: Restrict inbound connectivity to `VirtualNetwork` while denying raw `Internet` ingress.
*   **AKS Data-Plane Nodes Subnet**: Isolates node pools inside `nsg-aks-nodes-*` and supports opt-in forced tunneling (`enable_forced_tunneling`) via Hub Azure Firewall.

## 4. Azure Well-Architected Framework Five-Pillar Alignment

### 4.1 Reliability Pillar: Multi-AZ, GZRS, Backup, and Resource Locks

*   **3-Zone High Availability**: Default `availability_zones = ["1", "2", "3"]` spans all AKS system and user node pools, Application Gateway v2 instances, Public IPs, and optional Hub Azure Firewall deployments, plus `zone_balancing_enabled` in Production App Service Plans.
*   **Zero-Cold-Start Production Edge**: `effective_agw_min_capacity` automatically maintains at least **2 Application Gateway v2 instances** in `pro` (`0` in `eng`) for zone-resilient capacity under burst loads.
*   **Storage Geo-Zone Redundancy and Soft Delete**: Production `pro-mainbranch.tfvars` in `App-Core` uses `"GZRS"`, paired with blob versioning, change feed, 14-day blob/container soft delete, 90-day Key Vault soft-delete retention, and mandatory production purge protection.
*   **Production Deletion Locks**: Optional `CanNotDelete` `azurerm_management_lock` guardrails protect Hub VNets, AKS Log Analytics audit workspaces, and Production Key Vault / Storage Accounts when `enable_resource_locks = true`.

### 4.2 Security Pillar: Zero Trust, Defender for ARM, and L7 Edge WAF v2

*   **Decoupled L7 WAF Policy v2**: Legacy inline `waf_configuration` blocks in `App-Core` ([`21-app-gateway.tf`](../App-Core/terraform-manifests/modules/appcore_module/21-app-gateway.tf)) and `App-Catalog` ([`12-app-gateway.tf`](../App-Catalog/terraform-manifests/modules/appanalysis_module/12-app-gateway.tf)) are replaced with dedicated `azurerm_web_application_firewall_policy` resources enforcing `Prevention` mode, **`Microsoft_DefaultRuleSet` 2.1**, **`Microsoft_BotManagerRuleSet` 1.0**, request body inspection (128 KB limit), custom HTTP method blocking (`TRACE`/`TRACK`), and `AppGwSslPolicy20220101S` TLS 1.2+ hardening.
*   **Identity and Control-Plane Defense**: AKS enforces `local_account_disabled = true`, Workload Identity (`oidc_issuer_enabled = true`), and Cilium eBPF `network_data_plane` + `network_policy`. Client Key Vaults retain Compound Identity while offering `enable_client_keyvault_rbac` for pure Azure RBAC.
*   **Microsoft Defender for Cloud (Inc. Resource Manager)**: Pricing tiers in `Shared-Infra` dynamically elevate from `Free` in Engineering to `Standard` in Production across App Services, Key Vaults (`PerKeyVault`), Storage (`DefenderForStorageV2`), Containers, and Resource Manager (`Arm` / `PerApiCall`).

### 4.3 Cost Optimization Pillar: FinOps Budgets, Tag Inheritance, and Tiering

*   **Automated Consumption Budgets**: `Shared-Infra` (subscription-wide FinOps budget) along with `AKS`, `App-Core`, and `App-Catalog` (resource-group budgets, per tenant in `App-Catalog`) enforce automated monthly threshold notifications at **80% Actual**, **100% Actual**, and **110% Forecasted** consumption.
*   **Standardized FinOps Tagging Taxonomy**: Every stack propagates consistent FinOps tags (`CostCentre`, `WorkloadName`, `BusinessCriticality`, `DataClassification`, `OpsCommitment`) reinforced by CAF Management Group `Modify` tag inheritance policies.
*   **Premium v3 Plans and Environment Tiering**: Upgraded App Service Plans to `P1v3`/`P2v3` (Reservation/Savings Plan eligible) while keeping expensive Hub Azure Firewall and AKS Uptime SLA opt-in in `eng` sandboxes.

### 4.4 Operational Excellence Pillar: Diagnostic Settings, AMBA Alerts, and Native Tests

*   **Azure Monitor Diagnostic Settings**: `Shared-Infra` (Hub Azure Firewall), `AKS` (Kubernetes control plane), `App-Core` (App Gateway, Key Vaults, Backend API), and `App-Catalog` (per-tenant Key Vaults, Web Apps, App Gateways) stream `allLogs` and `AllMetrics` directly to dedicated Log Analytics Workspaces.
*   **Azure Monitor Baseline Alerts (AMBA)**: Dedicated Action Groups (`use_common_alert_schema = true`) and threshold Metric Alerts monitor AKS node CPU/memory (`>85%`), Application Gateway unhealthy backend hosts (`>0`), App Service HTTP 5xx spikes (`>5`), and Service Plan saturation (`>85%`).
*   **Continuous Verification**: Native Terraform `check` blocks, 5 native `terraform test` (`mock_provider`) suites, and `TFLint`, `Checkov`, and `Trivy` CI gates documented in [`413-END_TO_END_PIPELINE_SEQUENCE_AND_COMPLIANCE_GATES.md`](./413-END_TO_END_PIPELINE_SEQUENCE_AND_COMPLIANCE_GATES.md).

### 4.5 Performance Efficiency Pillar: Capacity Resilience Autoscaling and Cilium eBPF

*   **Capacity Resilience Autoscaling**: `azurerm_monitor_autoscale_setting` in `App-Core` and per-tenant `App-Catalog` scales App Service Plan workers elastically between zone-balanced minimums (`3` in zone-balanced `pro`, `1` otherwise) and configurable maximums (`10`) based on CPU telemetry (`>75%` scale out, `<30%` scale in), protecting against load spikes and throttling.
*   **High-Throughput eBPF Networking and Edge**: AKS runs Azure CNI powered by Cilium eBPF (supporting optional CNI Overlay), eliminating kube-proxy iptables bottlenecks and maximizing pod density per subnet alongside App Gateway v2 autoscale.

## 5. Feature-Flag Operating Modes Matrix

| Compliance Control | Variable / Flag | Default (PoC Safe Mode) | Hardened Corp Landing Zone Mode |
| :--- | :--- | :--- | :--- |
| **WAF v2 Rule Engine** | `waf_policy_mode`, `waf_drs_version` | `Prevention`, `DRS 2.1` | `Prevention`, `DRS 2.1`, `BotMgr 1.0` |
| **Multi-AZ Spread** | `availability_zones` | `["1", "2", "3"]` | `["1", "2", "3"]` |
| **AKS Local Accounts** | `aks_local_account_disabled` | `true` (Entra ID only) | `true` (Entra ID only) |
| **AKS eBPF Data Plane** | `aks_network_data_plane`, `aks_network_policy` | `cilium` / `cilium` | `cilium` / `cilium` (or `overlay`) |
| **Hub VNet and Private DNS** | `enable_hub_network`, `enable_private_dns_zones` | `true` / `true` | `true` / `true` |
| **Hub Azure Firewall** | `enable_azure_firewall`, `enable_forced_tunneling` | `false` (NAT Gateway active) | `true` (`Standard` or `Premium`) |
| **Diagnostics and AMBA** | `enable_diagnostic_settings`, `enable_amba_alerts` | `true` / `true` | `true` / `true` |
| **FinOps Budgets and Autoscale** | `enable_finops_budgets`, `enable_service_plan_autoscale` | `true` / `true` | `true` / `true` |
| **Production Resource Locks** | `enable_resource_locks` | `false` (CI teardown safe) | `true` (`CanNotDelete` in `pro`) |
| **Private Link Lockdown** | `enable_private_endpoints` | `false` (hosted runner safe) | `true` (private KV, Storage, WebApps) |
| **MG Subscription Attach** | `enable_subscription_associations` | `false` (`develop`) | `true` (`main` enterprise tenant, inc. AI) |

## 6. Control-to-Code Traceability Inventory

| CAF / Well-Architected Domain | Implemented Capability | Primary Source Evidence |
| :--- | :--- | :--- |
| **CAF Govern (Dec 2026)** | 11-MG Tree (incl. `lz_ai`) and 9 MG Policies | [`Platform-Governance/modules/caf_management_groups_module`](../Platform-Governance/terraform-manifests/modules/caf_management_groups_module/03-management-groups.tf) |
| **CAF Network Hub** | Regional Hub, NAT Gateway, Firewall, Private DNS | [`Shared-Infra/modules/sharedinfra_hub_network_module`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/04-hub-vnet-and-nsg.tf) |
| **CAF / WAF Security Posture** | Defender (`Arm` + `Containers` + `KeyVaults`), AMBA, Budget | [`05-microsoft-defender.tf`](../Shared-Infra/terraform-manifests/modules/sharedinfra_microsoft_defender_cloud/05-microsoft-defender.tf) |
| **WAF Operational and FinOps (AKS)** | AKS Diagnostics, AMBA Alerts, FinOps Budget, Lock | [`AKS/16-waf-observability-finops-governance.tf`](../AKS/terraform-manifests/modules/sharedinfra_aks_module/16-waf-observability-finops-governance.tf) |
| **WAF L7 Edge and TLS (Core)** | Decoupled WAF Policy DRS 2.1, BotMgr, `agw_min_capacity` | [`App-Core/21-app-gateway.tf`](../App-Core/terraform-manifests/modules/appcore_module/21-app-gateway.tf) |
| **WAF 5-Pillar Core Controls** | Diagnostics, AMBA Alerts, Autoscale, FinOps Budget, Locks | [`App-Core/38-waf-observability-finops-resilience.tf`](../App-Core/terraform-manifests/modules/appcore_module/38-waf-observability-finops-resilience.tf) |
| **WAF 5-Pillar Tenant Controls** | Per-Tenant Diagnostics, AMBA, Autoscale, Budgets, Locks | [`App-Catalog/22-waf-observability-finops-resilience.tf`](../App-Catalog/terraform-manifests/modules/appanalysis_module/22-waf-observability-finops-resilience.tf) |
| **WAF Compute Security** | Multi-AZ AKS, Cilium eBPF, Entra RBAC, Defender | [`AKS/06-aks-cluster.tf`](../AKS/terraform-manifests/modules/sharedinfra_aks_module/06-aks-cluster.tf) |
| **WAF Data Protection** | Blob Versioning, Soft Delete, 90-Day KV, Private Link | [`App-Core/37-private-endpoints.tf`](../App-Core/terraform-manifests/modules/appcore_module/37-private-endpoints.tf) |

---

## 7. Validated Reference Library (Official and Community)

- **[Microsoft Cloud Adoption Framework for Azure](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/)**
- **[Azure Landing Zone Architecture](https://learn.microsoft.com/en-us/azure/cloud-adoption-framework/ready/landing-zone/)**
- **[Microsoft Azure Well-Architected Framework](https://learn.microsoft.com/en-us/azure/well-architected/)**
- **[Azure Well-Architected Framework Pillars](https://learn.microsoft.com/en-us/azure/well-architected/pillars)**
- **[Microsoft FinOps Framework and Azure Cost Management](https://learn.microsoft.com/en-us/cloud-computing/finops/)**
- **[Azure Monitor Baseline Alerts (AMBA)](https://azure.github.io/azure-monitor-baseline-alerts/welcome/)**
- **[Azure Web Application Firewall Default Rule Set (DRS 2.1)](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/application-gateway-crs-rulegroups-rules)**
- **[Azure Kubernetes Service Network Plane with Cilium](https://learn.microsoft.com/en-us/azure/aks/azure-cni-powered-by-cilium)**
- **[HashiCorp Terraform Testing Framework](https://developer.hashicorp.com/terraform/language/tests)**

---

[⬅️ Previous: 141. Architecture Adoption and IPAM Guide](141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md) | [🏠 Home](../README.md) | [➡️ Next: 211. Module Design Patterns](211-TERRAFORM_MODULE_DESIGN_PATTERNS.md)

---

*Technical Documentation: CAF and Azure Well-Architected Compliance Architecture | Vision 2026 Architectural Guide*
