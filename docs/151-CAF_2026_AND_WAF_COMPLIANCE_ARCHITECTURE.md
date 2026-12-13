[⬅️ Previous: 141. Architecture Adoption and IPAM Guide](141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md) | [🏠 Home](../README.md) | [➡️ Next: 211. Module Design Patterns](211-TERRAFORM_MODULE_DESIGN_PATTERNS.md)

---

# 151. CAF and Azure Well-Architected Compliance Architecture

---

## 📑 Table of Contents

- [Strategic Overview and Compliance Model](#1-strategic-overview-and-compliance-model)
    - [Custom In-House Module Sovereignty](#11-custom-in-house-module-sovereignty)
    - [Disambiguating Azure Well-Architected Framework and Web Application Firewall](#12-disambiguating-azure-well-architected-framework-and-web-application-firewall)
- [Cloud Adoption Framework December 2026 Governance Plane](#2-cloud-adoption-framework-december-2026-governance-plane)
    - [Enterprise-Scale Management Group Hierarchy](#21-enterprise-scale-management-group-hierarchy)
    - [Policy-as-Code Guardrails and FinOps Attribution](#22-policy-as-code-guardrails-and-finops-attribution)
- [Hub-Spoke Connectivity and Private Link Topology](#3-hub-spoke-connectivity-and-private-link-topology)
    - [Symmetrical Hub-Spoke and Private Endpoints Diagram](#31-symmetrical-hub-spoke-and-private-endpoints-diagram)
    - [Micro-Segmentation and Application Gateway NSGs](#32-micro-segmentation-and-application-gateway-nsgs)
- [Azure Well-Architected Framework Five-Pillar Alignment](#4-azure-well-architected-framework-five-pillar-alignment)
    - [Reliability Pillar: Multi-AZ, GZRS, Backup, and Resource Locks](#41-reliability-pillar-multi-az-gzrs-backup-and-resource-locks)
    - [Security Pillar: Zero Trust, Defender for ARM, and L7 Edge WAF v2](#42-security-pillar-zero-trust-defender-for-arm-and-l7-edge-waf-v2)
    - [Cost Optimization Pillar: FinOps Budgets, Tag Inheritance, and Tiering](#43-cost-optimization-pillar-finops-budgets-tag-inheritance-and-tiering)
    - [Operational Excellence Pillar: Diagnostic Settings, AMBA Alerts, and Native Tests](#44-operational-excellence-pillar-diagnostic-settings-amba-alerts-and-native-tests)
    - [Performance Efficiency Pillar: Capacity Resilience Autoscaling and Cilium eBPF](#45-performance-efficiency-pillar-capacity-resilience-autoscaling-and-cilium-ebpf)
- [Feature-Flag Operating Modes Matrix](#5-feature-flag-operating-modes-matrix)
- [Control-to-Code Traceability Inventory](#6-control-to-code-traceability-inventory)
- [Categorized Architectural Delta: Original Repo vs Prior Agentic Releases vs December 2026 CAF and WAF](#7-categorized-architectural-delta-original-repo-vs-prior-agentic-releases-vs-december-2026-caf-and-waf)
    - [Three-Era Evolution Matrix](#71-three-era-evolution-matrix)
    - [Detailed Change Inventory by Category](#72-detailed-change-inventory-by-category)
- [End-to-End Lifecycle Completion Guide](#8-end-to-end-lifecycle-completion-guide)
- [Validated Reference Library (Official and Community)](#9-validated-reference-library-official-and-community)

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

```mermaid
flowchart LR
    Internet(["Public Internet"]) -->|HTTPS TLS 1.2+| AGW["App Gateway WAF v2<br/>(DRS 2.1 & BotMgr)"]
    subgraph HubVNet ["Regional Hub (10.100.0.0/22)"]
        AFW["Azure Firewall /<br/>NAT Gateway"]
        PDNS["Central Private DNS<br/>(6 PrivateLink Zones)"]
    end
    subgraph SpokeApp ["App-Core & Catalog (10.10.0.0/24)"]
        AGW -->|VNet Routing| WebApps["Linux Web Apps<br/>(VNet Integrated)"]
        WebApps -->|Private Link| PE["Private Endpoints<br/>(snet-pe /27)"]
    end
    subgraph SpokeAKS ["AKS Spoke (10.240.0.0/16)"]
        AKS["Multi-AZ AKS<br/>(Cilium eBPF)"]
    end
    SpokeApp <-->|Opt-In Peering| HubVNet
    SpokeAKS <-->|Opt-In Peering| HubVNet
    AKS -->|UDR 0.0.0.0/0| AFW
    PE -.->|DNS Resolution| PDNS
```

### 3.2 Micro-Segmentation and Application Gateway NSGs

Every workload and platform subnet enforces explicit `azurerm_network_security_group` rules:

*   **Application Gateway Subnets (`App-Core` and `App-Catalog`)**: Explicitly allow Azure control-plane health and management ports (`GatewayManager` TCP `65200-65535`), `AzureLoadBalancer`, and ports `443`/`80`.
*   **Internal Workloads, Private Endpoints, and WebApp Delegation Subnets**: Restrict inbound connectivity to `VirtualNetwork` while denying raw `Internet` ingress.
*   **AKS Data-Plane Nodes Subnet**: Isolates node pools inside `nsg-aks-nodes-*` and supports opt-in forced tunneling (`enable_forced_tunneling`) via Hub Azure Firewall.

## 4. Azure Well-Architected Framework Five-Pillar Alignment

```mermaid
flowchart TB
    WAF["Azure Well-Architected<br/>Dec 2026 (No AVM)"] --> Rel["1. Reliability<br/>Multi-AZ & GZRS<br/>CanNotDelete Locks"]
    WAF --> Sec["2. Security<br/>WAF v2 DRS 2.1<br/>Defender & PrivateLink"]
    WAF --> Cost["3. Cost Optimization<br/>FinOps Budgets 80/110%<br/>CAF Modify Tagging"]
    WAF --> Ops["4. Operational Excell.<br/>AMBA Metric Alerts<br/>allLogs & 5 Test Suites"]
    WAF --> Perf["5. Perf. Efficiency<br/>Service Plan Autoscale<br/>Cilium eBPF Overlay"]
```

### 4.1 Reliability Pillar: Multi-AZ, GZRS, Backup, and Resource Locks

*   **3-Zone High Availability**: Default `availability_zones = ["1", "2", "3"]` spans all AKS system and user node pools, Application Gateway v2 instances, Public IPs, and optional Hub Azure Firewall deployments, plus `zone_balancing_enabled` in Production App Service Plans.
*   **Zero-Cold-Start Production Edge**: `effective_agw_min_capacity` automatically maintains at least **2 Application Gateway v2 instances** in `pro` (`0` in `eng`) for zone-resilient capacity under burst loads.
*   **Storage Geo-Zone Redundancy and Soft Delete**: Production `pro-mainbranch.tfvars` in `App-Core` uses `"GZRS"`, paired with blob versioning, change feed, 14-day blob/container soft delete, 90-day Key Vault soft-delete retention, and mandatory production purge protection.
*   **Production Deletion Locks**: Optional `CanNotDelete` `azurerm_management_lock` guardrails protect Hub VNets, AKS Log Analytics audit workspaces, and Production Key Vault / Storage Accounts when `enable_resource_locks = true`.

### 4.2 Security Pillar: Zero Trust, Defender for ARM, and L7 Edge WAF v2

```mermaid
flowchart TB
    Client(["Internet Client"]) -->|HTTPS TLS 1.2+| PIP["Public IP Multi-AZ<br/>(Zones 1, 2, 3)"]
    PIP --> AGW["App Gateway WAF v2<br/>(NSG 65200-65535)"]
    Policy["WAF Policy v2<br/>Prevention Mode"] -.->|Attached Policy| AGW
    Policy --> DRS["Managed Rules:<br/>OWASP DRS 2.1"]
    Policy --> Bot["Managed Rules:<br/>BotManager 1.0"]
    Policy --> Custom["Custom Rule:<br/>Block TRACE TRACK"]
    AGW -->|HTTP/2 Backend| App["Linux Web Apps<br/>(snet-webapps /27)"]
    App -->|Private Link| PE["Private Endpoints<br/>KV 90d & Storage"]
```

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

## 7. Categorized Architectural Delta: Original Repo vs Prior Agentic Releases vs December 2026 CAF and WAF

### 7.1 Three-Era Evolution Matrix

| Dimension | Era 1: Original Repo (`terraform-azure-devops` `v1.8.13`) | Era 2: Prior Agentic Blueprint (`v2.0.0`–`v2.1.0-agentic`, Pre-Audit) | Era 3: Dec 2026 CAF and WAF Hardened Blueprint (`v2.2.0`–`v2.4.1-agentic`) |
| :--- | :--- | :--- | :--- |
| **Terraform and Providers** | Terraform `~> 1.4`, AzureRM `~> 3.63`, AzureAD `~> 2.39`, Atlas `mongodbatlas_cluster` | Terraform `>= 1.9`, AzureRM `~> 4.0`, AzureAD `~> 3.0`, `mongodbatlas_advanced_cluster` | Validated on Terraform `1.15.6` and AzureRM `4.81.0`; removed invalid `DOCKER_REGISTRY_SERVER_*` keys and plan-unknown `count` |
| **CAF Management Groups and Policies** | None (`Shared-Infra` DNS/Defender at subscription scope only) | None (parity focus with Era 1 `.tfvars`) | Tier-0 `Platform-Governance/` (custom module, zero AVM): **11 MGs** (Workload LZs + `lz_ai`) + **9 MG Azure Policies** (`CostCentre` `Modify` inheritance, Corp PIP deny) |
| **Network Topology and IPAM** | Standalone VNets; overlapping AKS/Service CIDR assumptions | Same Era 1 CIDRs; unverified against Hub-Spoke | Hub `10.100.0.0/22` (NE) / `10.101.0.0/22` (US) + NAT GW + opt-in Firewall + 6 PrivateLink DNS zones; AKS `10.240.0.0/16` (`10.0.0.0/19` svc); `snet-pe`, `snet-webapps`, `GatewayManager` NSG |
| **L7 WAF and Edge Security** | Inline `waf_configuration` block (`OWASP 3.2`, Prevention) | Inline `waf_configuration`; TLS defaults | Standalone `azurerm_web_application_firewall_policy` (`DRS 2.1` + `BotManager 1.0`, `TRACE`/`TRACK` rule), `AppGwSslPolicy20220101S`, Multi-AZ, `agw_min_capacity = 2` in `pro` |
| **Identity, Defender, and Keys** | Static SP secrets, Defender baseline, Access Policies | Partial OIDC migration; obfuscated placeholder GUIDs in some files | Official Entra/Graph/Defender GUIDs restored; Defender for `Arm` (`PerApiCall`), `Standard` in `pro`; `aks_local_account_disabled = true`; optional client KV RBAC |
| **Well-Architected Cost and Ops** | Single Law per stack; no budgets, no AMBA alerts, no autoscale (`P1v2`/`P2v2`) | No FinOps budgets, no Diagnostic Settings, no AMBA metric alerts | `azurerm_monitor_diagnostic_setting` (`allLogs`/`AllMetrics`), AMBA Action Groups + Metric Alerts, Subscription + RG FinOps Budgets (`80/100/110%`), `P2v3`/`P1v3` Autoscale, opt-in `CanNotDelete` locks |
| **Pipelines and Secret Hygiene** | Per-folder pipelines; `-var secret_*=$(...)` CLI flags; `ubuntu-20.04` | Root `ubuntu-latest` + `TF_VAR_` draft, pre-sequence DAG | Zero CLI `-var secret_*` flags (`TF_VAR_secret_*` env-only), OIDC, 7-stage forward/reverse `pipelines/` DAGs + `TFLint`/`Checkov`/`Trivy` gate template |
| **Verification and Repo Cleanliness** | Validated in live enterprise Azure; ~1.4 GB binary media in Git | Untested on AzureRM v4; incomplete `.tftest.hcl` coverage; historical PII in Git | Git history scrubbed; **9/9 Terraform roots validate**; **5/5 native `terraform test` suites (8/8 runs) pass**; open directly rendered Mermaid diagrams; HTTP-200 link checks |

### 7.2 Detailed Change Inventory by Category

#### Category A: Agentic Audit Remediations and Runtime Fixes (`v2.2.0`–`v2.4.0-agentic`)
*   **AKS IPAM De-Confliction**: Parameterized `aks_vnet_cidr = "10.240.0.0/16"` (`nodes`, `pods`, `api` subnets) and `aks_service_cidr = "10.0.0.0/19"` (`dns_service_ip = "10.0.0.10"`), eliminating CIDR collisions with Workload Spokes (`10.10.0.0/24`) and Regional Hubs (`10.100.0.0/22`, `10.101.0.0/22`).
*   **Official Built-In GUID Restoration**: Restored canonical Microsoft Graph well-known App IDs, Defender for Cloud built-in CIS/MCSB initiative GUIDs, and Entra role names mistakenly sanitized in early agentic drafts.
*   **AzureRM v4 Runtime Compatibility**: Removed redundant `DOCKER_REGISTRY_SERVER_*` entries inside `app_settings` across `App-Core` (`17-`..`20-`) and `App-Catalog` (`11-`) that `azurerm v4.81.0` rejects at `plan` time because `site_config.application_stack` owns them.
*   **Plan-Time Unknown `count` Elimination**: Decoupled `azurerm_monitor_diagnostic_setting.hub_firewall_diag` `count` from computed `var.log_analytics_workspace_id` in `Shared-Infra`, preventing Terraform plan failures on greenfield applies.
*   **Mock-Plan Index Resilience**: Protected `kubelet_identity[0].object_id` references in `AKS` `12-acr.tf` and `14-rbac.tf` with `try(..., azurerm_user_assigned_identity.aks_cluster.principal_id)` so offline mocked plans evaluate cleanly while live Azure plans remain unchanged.
*   **Security and Repository Sanitization**: Eliminated active `-var secret_*` CLI invocations (`env: TF_VAR_secret_*` exclusively) and scrubbed historical PII/phone artifacts across commits and tags.

#### Category B: Microsoft CAF December 2026 Governance (`Platform-Governance/`, Zero AVM)
*   Added custom [`caf_management_groups_module`](../Platform-Governance/terraform-manifests/modules/caf_management_groups_module/03-management-groups.tf) without external AVM wrappers.
*   Built an **11-node Management Group hierarchy** aligned with Microsoft Learn Dec 2026 **Workload Landing Zones** and dedicated **`mg-caf-*-lz-ai` (`Workload Landing Zones - AI and Data`)**.
*   Enforced **9 MG-scoped built-in Azure Policies** (`caf-allowed-locations`, `caf-mcsb-baseline`, `caf-req-rg-env-tag`, `caf-req-rg-cost-tag`, `caf-inh-cost-tag` with `Modify` + `SystemAssigned`, `caf-sa-https-only`, `caf-corp-no-pip`, `caf-corp-sa-nopub`, `caf-kv-purge-protect`).

#### Category C: Hub-Spoke Connectivity and Private Link (`Shared-Infra`, Spokes)
*   Added [`sharedinfra_hub_network_module`](../Shared-Infra/terraform-manifests/modules/sharedinfra_hub_network_module/04-hub-vnet-and-nsg.tf) with non-overlapping Regional Hub VNets (`10.100.0.0/22` and `10.101.0.0/22`), zonal NAT Gateway, opt-in Multi-AZ Azure Firewall (`FirewallPolicy` threat intel `Deny`), and **6 centralized Private Link DNS zones**.
*   Added dedicated `snet-pe` (`/27`), `snet-webapps` (`/27` `Microsoft.Web/serverFarms`), Application Gateway NSG `GatewayManager` (`65200-65535`) rule, and opt-in Private Endpoints in `App-Core` and `App-Catalog`.

#### Category D: Azure Well-Architected Framework Five Pillars and L7 Edge WAF v2
*   **Reliability**: Multi-AZ `["1", "2", "3"]`, `GZRS` production storage in `App-Core`, zero-cold-start `effective_agw_min_capacity = 2` in `pro`, Blob Versioning + Change Feed + 14-day soft delete, 90-day Key Vault soft delete + `purge_protection_enabled`, `purge_soft_delete_on_destroy = false`, and opt-in `CanNotDelete` `azurerm_management_lock`.
*   **Security**: Standalone `azurerm_web_application_firewall_policy` (`Prevention`, `Microsoft_DefaultRuleSet 2.1`, `Microsoft_BotManagerRuleSet 1.0`, custom `TRACE`/`TRACK`), `AppGwSslPolicy20220101S`, Defender `Standard` in `pro` including `Arm`/`PerApiCall`, AKS `local_account_disabled = true`, Cilium eBPF + Workload Identity, and optional `enable_client_keyvault_rbac`.
*   **Cost Optimization (FinOps)**: Monthly `azurerm_consumption_budget_subscription` (`Shared-Infra`) and `azurerm_consumption_budget_resource_group` (`AKS`, `App-Core`, per-tenant `App-Catalog`) alerting at `80%`, `100%` Actual, and `110%` Forecasted, plus standardized `CostCentre`, `WorkloadName`, `BusinessCriticality`, `DataClassification`, and `OpsCommitment` tags.
*   **Operational Excellence (AMBA)**: `azurerm_monitor_diagnostic_setting` (`allLogs`/`AllMetrics`) and **AMBA** `azurerm_monitor_action_group` + `azurerm_monitor_metric_alert` monitoring AKS CPU/memory (`>85%`), App Gateway `UnhealthyHostCount` (`>0`), Backend `Http5xx` (`>5`), and Service Plan CPU (`>85%`).
*   **Performance Efficiency**: Upgraded App Service Plans to `P2v3`/`P1v3`, added `azurerm_monitor_autoscale_setting` CPU scaling (`>75%` out / `<30%` in), and enabled Cilium eBPF / optional CNI Overlay on AKS.

#### Category E: Sequenced End-to-End Pipelines (`pipelines/`)
*   Created unified 7-tier forward ([`01-master-caf-waf-provision-sequence-pipeline.yml`](../pipelines/01-master-caf-waf-provision-sequence-pipeline.yml)) and reverse teardown ([`02-master-caf-waf-destroy-sequence-pipeline.yml`](../pipelines/02-master-caf-waf-destroy-sequence-pipeline.yml)) DAG orchestrators plus scheduled/PR audit ([`03-caf-waf-compliance-audit-pipeline.yml`](../pipelines/03-caf-waf-compliance-audit-pipeline.yml)).
*   Wired shared [`include-caf-waf-security-gates.yml`](../pipelines/templates/include-caf-waf-security-gates.yml) (`terraform fmt -check`, `terraform test`, `tflint`, `checkov`, `trivy config`) into all 7 stack validation templates.

#### Category F: Offline Verification and Vision 2026 Documentation
*   Created **5 native `terraform test` suites** (`mock_provider` plan-mode across `Platform-Governance`, `Shared-Infra`, `AKS`, `App-Catalog`, `App-Core`) passing `8/8` assertions offline alongside `9/9` `terraform validate` roots.
*   Added Manuals `151` and `413`, root `AGENTS.md`, `.markdownlint-cli2.yaml`, uncollapsed native Mermaid diagrams, and updated model provenance across `README.md`, `CHANGELOG.md`, `GEMINI.md`, and `.well-known/ai-context.md`.

## 8. End-to-End Lifecycle Completion Guide

```mermaid
flowchart LR
    P0["Phase 0: Day-0 Stack<br/>Day0-Bootstrap & OIDC<br/>TF_VAR_secret_* Env"] --> P1["Phase 1: Offline Gate<br/>fmt & validate 10/10<br/>terraform test 6/6"]
    P1 --> P2["Phase 2: ENG Rollout<br/>develop Branch DAG<br/>PoC-Safe Cost Tier"]
    P2 --> P3["Phase 3: PRO Harden<br/>main ManualValidation<br/>FW, PE & Locks On"]
    P3 --> P4["Phase 4: Day-2 SRE<br/>AMBA, FinOps & Drift<br/>StateOps Break-Glass"]
    P4 --> P5["Phase 5: Decommission<br/>Disable Locks First<br/>Reverse 7-Tier Destroy"]
```

Follow these six sequential phases to execute the entire cloud lifecycle in a live tenant (see [`413-END_TO_END_PIPELINE_SEQUENCE_AND_COMPLIANCE_GATES.md`](./413-END_TO_END_PIPELINE_SEQUENCE_AND_COMPLIANCE_GATES.md) for pipeline parameters):

1.  **Phase 0 — Day-0 Foundation Bootstrap (`Day0-Bootstrap/` & `scripts/day0-bootstrap-tfstate-and-oidc.sh`)**: Run [`scripts/day0-bootstrap-tfstate-and-oidc.sh`](../scripts/day0-bootstrap-tfstate-and-oidc.sh) to provision the remote state Storage Account (`rg-azuredevops-pro` / `sttfstateenterprisepro`), private container (`citfstatefilespro`), and Entra OIDC Federated Identity Credentials (managed ongoing via [`00-day0-bootstrap-foundation-pipeline.yml`](../pipelines/00-day0-bootstrap-foundation-pipeline.yml)), then populate masked Variable Groups (`env: TF_VAR_secret_*`).
2.  **Phase 1 — Local and PR Static Compliance Verification**: Verify formatting, syntax across **10** roots, **6** mocked compliance test suites, Checkov, Trivy, and TFLint locally before opening a PR to `develop`:
    ```bash
    terraform fmt -check -recursive
    terraform validate
    terraform test
    ```
3.  **Phase 2 — Engineering (`develop`) 7-Tier Provisioning**: Trigger [`01-master-caf-waf-provision-sequence-pipeline.yml`](../pipelines/01-master-caf-waf-provision-sequence-pipeline.yml) on `develop`. All 7 stages execute sequentially in PoC-safe cost mode (`Free` Defender/AKS SLA, NAT Gateway instead of Azure Firewall, `agw_min_capacity = 0`).
4.  **Phase 3 — Production (`main`) Hardened Promotion**: Promote `develop -> main` via PR, approve each `ManualValidation@0` gate, and enable Corp Landing Zone hardening toggles (`enable_subscription_associations`, `enable_azure_firewall`, `enable_hub_peering`, `enable_private_endpoints`, `enable_app_service_zone_balancing`, `enable_resource_locks`).
5.  **Phase 4 — Day-2 SRE, Drift Detection, and FinOps Operations**: Monitor Log Analytics diagnostic workspaces (`allLogs`), AMBA Metric Alerts (`UnhealthyHostCount`, `Http5xx`, AKS CPU/Mem), Service Plan autoscale events, monthly `80%`/`100%`/`110%` FinOps budgets, plus weekday live cloud drift detection (`-detailed-exitcode`) and gated 7-layer StateOps break-glass surgery via [`04-day2-sre-drift-and-stateops-pipeline.yml`](../pipelines/04-day2-sre-drift-and-stateops-pipeline.yml).
6.  **Phase 5 — Safe Unlock and Reverse-Order Teardown**: Keep `unlockProductionLocksBeforeDestroy: true` on [`02-master-caf-waf-destroy-sequence-pipeline.yml`](../pipelines/02-master-caf-waf-destroy-sequence-pipeline.yml) so `CanNotDelete` locks are safely removed prior to destruction (Stage 0 Blast-Radius Approval -> `App-Core` -> `App-Catalog` -> `Day2-ops` -> `AKS` -> `App-Users` -> `Shared-Infra` -> `Platform-Governance`).

---

## 9. Validated Reference Library (Official and Community)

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
