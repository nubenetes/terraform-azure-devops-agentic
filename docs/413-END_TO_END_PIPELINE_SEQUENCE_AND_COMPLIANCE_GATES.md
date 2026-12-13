[⬅️ Previous: 412. Pipeline Security and Governance](412-AZURE_DEVOPS_PIPELINE_SECURITY_AND_GOVERNANCE.md) | [🏠 Home](../README.md) | [➡️ Next: 421. Observability and Day2 Operations](421-OBSERVABILITY_AND_DAY2_OPERATIONS.md)

---

# 413. End-to-End Pipeline Sequence and Compliance Gates

---

## 📑 Table of Contents

- [Master Orchestration Philosophy](#1-master-orchestration-philosophy)
- [Seven-Domain Provisioning DAG](#2-seven-domain-provisioning-dag)
    - [Forward Dependency Sequence Diagram](#21-forward-dependency-sequence-diagram)
    - [Stage-by-Stage Execution Contract](#22-stage-by-stage-execution-contract)
    - [Automated CAF and WAF Resource Coverage and Cross-Stage Output Wiring](#23-automated-caf-and-waf-resource-coverage-and-cross-stage-output-wiring)
- [Reverse-Dependency Teardown Sequence](#3-reverse-dependency-teardown-sequence)
    - [Reverse Destruction Flow Diagram](#31-reverse-destruction-flow-diagram)
- [Shift-Left Security and Compliance Gates](#4-shift-left-security-and-compliance-gates)
    - [Automated Security Scanning Pipeline](#41-automated-security-scanning-pipeline)
    - [Offline Native Terraform Compliance Testing](#42-offline-native-terraform-compliance-testing)
- [Pipeline Asset Inventory](#5-pipeline-asset-inventory)
- [Operational Runbook: Completing the Full Infrastructure Lifecycle](#6-operational-runbook-completing-the-full-infrastructure-lifecycle)
    - [Phase 0: Remote State, Entra ID OIDC Federation, and Variable Groups](#61-phase-0-remote-state-entra-id-oidc-federation-and-variable-groups)
    - [Phase 1: Local and Pull-Request Compliance Verification](#62-phase-1-local-and-pull-request-compliance-verification)
    - [Phase 2 and Phase 3: Engineering Rollout and Production Hardening Promotion](#63-phase-2-and-phase-3-engineering-rollout-and-production-hardening-promotion)
    - [Phase 4 and Phase 5: Day-2 Observability and Safe Reverse Decommissioning](#64-phase-4-and-phase-5-day-2-observability-and-safe-reverse-decommissioning)
- [Validated Reference Library (Official and Community)](#7-validated-reference-library-official-and-community)

---

## 1. Master Orchestration Philosophy

While every domain folder preserves its standalone provisioning and destroy pipelines for targeted hotfixes, full landing zone deployments require deterministic cross-stack ordering. The root [`pipelines/`](../pipelines/) directory provides five Azure DevOps YAML orchestrators covering **Day 0 Foundation -> Day 1 Provisioning -> Day 2 SRE & Live Drift -> Day N Decommission**:

```mermaid
flowchart LR
    D0["Day 0: Foundation<br/>Day0-Bootstrap Stack<br/>tfstate & OIDC FICs"] --> D1["Day 1: Provisioning<br/>7-Stage Master DAG<br/>PR Offline Gates (10)"]
    D1 --> D2["Day 2: SRE & Ops<br/>Live Drift Check<br/>AMBA, FinOps, StateOps"]
    D2 --> DN["Decommission<br/>Unlock CanNotDelete<br/>7-Stage Reverse Destroy"]
```

*   **Zero Secret Exposure**: Every stage authenticates via Workload Identity Federation (`ARM_USE_OIDC: 'true'`) and passes sensitive values strictly through masked `env:` `TF_VAR_secret_*` mappings (`0` CLI `-var secret_*` flags).
*   **Per-Stage Blast-Radius Isolation**: Each domain maintains an isolated `.tfstate` blob and distinct pipeline plan artifact (`plan-<layerKey>`), preventing state locks or naming collisions across concurrent stages.
*   **Shift-Left Quality and Security**: Every validation template embeds `terraform fmt -check`, offline `terraform test` suites, `TFLint`, `Checkov`, and `Trivy` before generating a speculative plan.

## 2. Seven-Domain Provisioning DAG

Defined in [`01-master-caf-waf-provision-sequence-pipeline.yml`](../pipelines/01-master-caf-waf-provision-sequence-pipeline.yml), infrastructure creation enforces strict `dependsOn` chaining with `in(dependencies.<stage>.result, 'Succeeded', 'Skipped')` so engineers can skip optional layers without breaking downstream stages.

### 2.1 Forward Dependency Sequence Diagram

```mermaid
flowchart TB
    S0["Stage 0:<br/>Platform-Governance<br/>(CAF MG & Policy)"] --> S1["Stage 1:<br/>Shared-Infra<br/>(Hub Net, DNS, Defender)"]
    S1 --> S2["Stage 2:<br/>App-Users<br/>(Entra ID & CAP)"]
    S1 --> S3["Stage 3:<br/>AKS Compute<br/>(Multi-AZ & Cilium)"]
    S2 --> S3
    S3 --> S4["Stage 4:<br/>Day2-ops<br/>(Prometheus & Ingress)"]
    S2 --> S5["Stage 5:<br/>App-Catalog<br/>(WAF v2 & Catalog)"]
    S4 --> S5
    S2 --> S6["Stage 6:<br/>App-Core<br/>(Workloads & Backup)"]
    S4 --> S6
    S5 --> S6
```

### 2.2 Stage-by-Stage Execution Contract

Inside every stage, [`jobs-provision-terraform-layer.yml`](../pipelines/templates/jobs-provision-terraform-layer.yml) executes four chained jobs:

1.  **`Validate_<layerKey>`**: Checks out source manifests, initializes backend, runs `terraform validate`, and invokes the shared security and test gates template.
2.  **`Plan_<layerKey>`**: Generates an immutable binary plan (`-out=.../<layerKey>.tfplan`) with environment `.tfvars` and publishes `plan-<layerKey>`.
3.  **`Approve_<layerKey>`**: Pauses on `ManualValidation@0` for `main` branch or `pro` targets (up to 24 hours).
4.  **`Apply_<layerKey>`**: Downloads the reviewed plan artifact and applies the exact diff without drift (and exports Hub outputs in Stage 1 or runs Entra ID CSA PowerShell in Stage 6).

### 2.3 Automated CAF and WAF Resource Coverage and Cross-Stage Output Wiring

```mermaid
flowchart LR
    S0["Stage 0: Governance<br/>11 MGs & 9 Policies"] --> S1["Stage 1: Shared-Infra<br/>Hub, DNS, Arm, Budget"]
    S1 -->|exportHub Outputs| S3["Stage 3: AKS<br/>Cilium, Diag & AMBA"]
    S1 -->|exportHub Outputs| S5["Stage 5: App-Catalog<br/>WAF DRS 2.1, PE & Auto"]
    S1 -->|exportHub Outputs| S6["Stage 6: App-Core<br/>WAF, Budgets & Locks"]
    S6 -->|exportAppCore| CSA["Post-Apply Job<br/>Entra ID CSA (ABAC)"]
```

Every resource depicted in the CAF-2026 and Azure WAF 2026 architecture diagrams is automated by both the master orchestrators and its dedicated layer pipeline on Terraform `1.15.6` with masked `TF_VAR_` secrets:

| Architecture Layer | CAF and Well-Architected Resources Automated | Master Stage (`01` / `02`) | Standalone Pipeline |
| :--- | :--- | :--- | :--- |
| **Platform-Governance** | 11 CAF Dec 2026 MGs (`Workload LZs` + `lz_ai`), 9 MG Policies (`CostCentre` `Modify` tag inheritance, Corp PIP deny), subscription associations | `Stage0` / `Reverse7` | [`01-terraform-provision-platform-governance-pipeline.yml`](../Platform-Governance/01-terraform-provision-platform-governance-pipeline.yml) |
| **Shared-Infra** | Regional Hub VNets (`10.100.0.0/22` / `10.101.0.0/22`), 6 PrivateLink DNS zones, NAT GW, opt-in Firewall + diagnostics, Defender (`Arm`/`PerApiCall`), AMBA Action Group, Subscription FinOps Budget | `Stage1` / `Reverse6` | [`01-terraform-provision-sharedinfra-pipeline.yml`](../Shared-Infra/01-terraform-provision-sharedinfra-pipeline.yml) |
| **App-Users** | Microsoft Entra ID groups, users, RBAC and Conditional Access baselines | `Stage2` / `Reverse5` | [`01-terraform-provision-appcore-users-pipeline.yaml`](../App-Users/01-terraform-provision-appcore-users-pipeline.yaml) |
| **AKS** | Multi-AZ AKS (`["1","2","3"]`), Cilium eBPF / Overlay, Defender, `exportHub` peering + UDR, SSH key download, `allLogs` Diagnostics, AMBA CPU/Mem alerts, RG FinOps Budget, `CanNotDelete` lock | `Stage3` / `Reverse4` | [`01-terraform-provision-AKS-pipeline.yml`](../AKS/01-terraform-provision-AKS-pipeline.yml) |
| **Day2-ops** | Ingress-NGINX, cert-manager, Prometheus & Grafana via SSH key + AKS kubeconfig secrets | `Stage4` / `Reverse3` | [`01-terraform-provision-day2ops-pipeline.yml`](../Day2-ops/01-terraform-provision-day2ops-pipeline.yml) |
| **App-Catalog** | Per-tenant `WAF Policy DRS 2.1` + `BotManager 1.0`, Multi-AZ AppGW, `P1v3` Autoscale, Private Endpoints + Hub DNS wiring, per-tenant Diagnostics, AMBA Alerts, FinOps Budgets, `CanNotDelete` locks | `Stage5` / `Reverse2` | [`01-terraform-provision-catalog3-pipeline.yml`](../App-Catalog/01-terraform-provision-catalog3-pipeline.yml) |
| **App-Core** | `WAF Policy DRS 2.1` + `BotManager 1.0`, Multi-AZ AppGW (`agw_min_capacity=2` in `pro`), `P2v3` Autoscale, `GZRS` Storage, 90d Key Vault, Private Endpoints, Diagnostics, AMBA, FinOps Budget, `CanNotDelete` locks, post-apply Entra CSA | `Stage6` / `Reverse1` | [`01-terraform-provision-appcore-pipeline.yml`](../App-Core/01-terraform-provision-appcore-pipeline.yml) |

## 3. Reverse-Dependency Teardown Sequence

Defined in [`02-master-caf-waf-destroy-sequence-pipeline.yml`](../pipelines/02-master-caf-waf-destroy-sequence-pipeline.yml), environment decommissioning prevents orphaned Kubernetes Load Balancers, locked Key Vaults, or dangling Private DNS references by executing an explicit reverse graph preceded by a mandatory blast-radius approval gate (`Destroy_Approval_Gate`).

### 3.1 Reverse Destruction Flow Diagram

```mermaid
flowchart TB
    Gate{"Stage 0:<br/>Blast-Radius Approval<br/>(ManualValidation@0)"} --> R1["1. Destroy App-Core<br/>(Apps, WAF, Backup)"]
    R1 --> R2["2. Destroy App-Catalog<br/>(Catalog & DB Tiers)"]
    R2 --> R3["3. Destroy Day2-ops<br/>(Helm & Ingress Charts)"]
    R3 --> R4["4. Destroy AKS<br/>(Node Pools & Cluster)"]
    R4 --> R5["5. Destroy App-Users<br/>(Entra Groups & CAP)"]
    R5 --> R6["6. Destroy Shared-Infra<br/>(Hub VNet, DNS, MDC)"]
    R6 --> R7["7. Destroy Governance<br/>(Management Groups)"]
```

## 4. Shift-Left Security and Compliance Gates

### 4.1 Automated Security Scanning Pipeline

[`include-caf-waf-security-gates.yml`](../pipelines/templates/include-caf-waf-security-gates.yml) is wired directly into `templates/terraform-validate.yml` (and `.yaml` in `App-Users`) across all seven infrastructure stacks as well as the continuous scheduled audit pipeline [`03-caf-waf-compliance-audit-pipeline.yml`](../pipelines/03-caf-waf-compliance-audit-pipeline.yml):

*   **Code Hygiene**: Enforces canonical formatting via `terraform fmt -check -recursive` and provider lint rules via `tflint --recursive`.
*   **CIS/WAF Policy Checks**: Executes `checkov --framework terraform`, emitting JUnit XML artifacts ingested into Azure DevOps Test Plans via `PublishTestResults@2`.
*   **Misconfiguration Scanning**: Runs `trivy config --severity HIGH,CRITICAL`, operating in advisory mode on `develop` and strict blocking mode (`failOnSecurityFindings: true`) on `main`.
*   **Documentation Integrity**: Nightly audit runs `scripts/validate_mermaid.py` to guarantee zero broken Mermaid architecture diagrams.

### 4.2 Offline Native Terraform Compliance Testing

Five stacks ship declarative [`caf_waf_compliance.tftest.hcl`](../App-Core/terraform-manifests/tests/caf_waf_compliance.tftest.hcl) test suites built with Terraform `mock_provider` blocks, enabling sub-minute offline verification of the 11-MG / 9-policy CAF hierarchy, non-overlapping Hub/AKS IPAM CIDRs, `Microsoft_DefaultRuleSet 2.1` WAF policies, Multi-AZ spreading (`["1", "2", "3"]`), Cilium eBPF networking, `P2v3` Service Plan autoscaling, AMBA alerts, FinOps budgets, and 90-day Key Vault retention without cloud credentials.

## 5. Pipeline Asset Inventory

| Pipeline Asset | Purpose | Scope |
| :--- | :--- | :--- |
| [`00-day0-bootstrap-foundation-pipeline.yml`](../pipelines/00-day0-bootstrap-foundation-pipeline.yml) | Day-0 Remote State Storage (GZRS) and OIDC Federated Identity reconciliation | Foundation Tier |
| [`01-master-caf-waf-provision-sequence-pipeline.yml`](../pipelines/01-master-caf-waf-provision-sequence-pipeline.yml) | End-to-end 7-stage forward deployment orchestrator | Full Ecosystem |
| [`02-master-caf-waf-destroy-sequence-pipeline.yml`](../pipelines/02-master-caf-waf-destroy-sequence-pipeline.yml) | Reverse-dependency teardown with blast-radius gate and lock removal | Full Ecosystem |
| [`03-caf-waf-compliance-audit-pipeline.yml`](../pipelines/03-caf-waf-compliance-audit-pipeline.yml) | Non-mutating PR and nightly compliance matrix | All 10 TF Roots |
| [`04-day2-sre-drift-and-stateops-pipeline.yml`](../pipelines/04-day2-sre-drift-and-stateops-pipeline.yml) | Live cloud drift detection (`-detailed-exitcode`) and break-glass StateOps | All 7 Layers |
| [`include-caf-waf-security-gates.yml`](../pipelines/templates/include-caf-waf-security-gates.yml) | Shared fmt, `terraform test`, TFLint, Checkov, Trivy | All Stack Validators |
| [`jobs-provision-terraform-layer.yml`](../pipelines/templates/jobs-provision-terraform-layer.yml) | Parameterized Validate, Plan, Approve, Apply chain | Master Provisioning |
| [`jobs-destroy-terraform-layer.yml`](../pipelines/templates/jobs-destroy-terraform-layer.yml) | Parameterized Init, Unlock, and Destroy job template | Master Teardown |
| [`jobs-sre-layer-drift-and-stateops.yml`](../pipelines/templates/jobs-sre-layer-drift-and-stateops.yml) | Live `-detailed-exitcode` drift, state backups, and gated StateOps | Master SRE Ops |

## 6. Operational Runbook: Completing the Full Infrastructure Lifecycle

### 6.1 Phase 0: Remote State, Entra ID OIDC Federation, and Variable Groups

1.  **Execute Day-0 Bootstrap (IaC)**: Run [`scripts/day0-bootstrap-tfstate-and-oidc.sh`](../scripts/day0-bootstrap-tfstate-and-oidc.sh) against [`Day0-Bootstrap/`](../Day0-Bootstrap/) to create `rg-azuredevops-pro` / `sttfstateenterprisepro` (`GZRS`, Entra ID auth, 30-day soft delete, optional `CanNotDelete` lock), the private `citfstatefilespro` container, and Entra User Assigned Identities with OIDC Federated Identity Credentials. Keep subsequent OIDC rotations managed via [`00-day0-bootstrap-foundation-pipeline.yml`](../pipelines/00-day0-bootstrap-foundation-pipeline.yml).
2.  **Populate Masked Variable Groups**: Store sensitive inputs (`secret_mongodb_atlas_*`, `secret_appGatewayListenerSecure`, `secret_docker_registry_server_password`, etc.) exclusively inside Azure DevOps secret Library groups mapped to `env: TF_VAR_secret_*`.

### 6.2 Phase 1: Local and Pull-Request Compliance Verification

Before merging feature branches into `develop`, execute local validation and trigger PR validation via [`03-caf-waf-compliance-audit-pipeline.yml`](../pipelines/03-caf-waf-compliance-audit-pipeline.yml):

*   Verify HCL formatting across all stacks (`terraform fmt -check -recursive`).
*   Validate provider schemas across all **10** Terraform roots (`terraform init -backend=false && terraform validate`).
*   Execute all **6** offline mocked `terraform test` suites (`Day0-Bootstrap`, `Platform-Governance`, `Shared-Infra`, `AKS`, `App-Catalog`, `App-Core`).
*   Resolve any `Checkov`, `Trivy`, `TFLint`, or `scripts/validate_mermaid.py` findings before requesting PR approval.

### 6.3 Phase 2 and Phase 3: Engineering Rollout and Production Hardening Promotion

1.  **Engineering (`develop` -> `eng`)**: Run [`01-master-caf-waf-provision-sequence-pipeline.yml`](../pipelines/01-master-caf-waf-provision-sequence-pipeline.yml) against `develop`. All 7 layers deploy sequentially with FinOps cost guardrails (`Free` Defender/AKS SLA tiers, zonal NAT Gateway, `agw_min_capacity = 0`, diagnostics + AMBA alerts + monthly budgets active).
2.  **Production Promotion (`main` -> `pro`)**: Merge `develop` into `main` via Pull Request. Trigger [`01-master-caf-waf-provision-sequence-pipeline.yml`](../pipelines/01-master-caf-waf-provision-sequence-pipeline.yml) on `main`, review each `Plan_<layer>` diff, approve `ManualValidation@0` gates, and enable Corp Landing Zone hardening variables (`enable_subscription_associations`, `enable_azure_firewall`, `enable_hub_peering`, `enable_forced_tunneling`, `enable_private_endpoints`, `enable_app_service_zone_balancing`, `enable_resource_locks`).

### 6.4 Phase 4 and Phase 5: Day-2 Observability and Safe Reverse Decommissioning

1.  **Day-2 SRE Operations and Live Drift**: Monitor Centralized Log Analytics Workspaces (`allLogs` / `AllMetrics`), respond to **AMBA** email/Action Group notifications (`UnhealthyHostCount`, `Http5xx`, AKS CPU/Mem), track App Service Plan autoscaling events, review `80%`/`100%`/`110%` FinOps budget alerts, and rely on weekday [`04-day2-sre-drift-and-stateops-pipeline.yml`](../pipelines/04-day2-sre-drift-and-stateops-pipeline.yml) runs (`terraform plan -detailed-exitcode` across all 7 live layers, plus on-demand `state-list-and-backup`, `refresh-only`, `force-unlock`, `state-rm`, and `state-import` with pre-change backups and `ManualValidation@0` gates).
2.  **Safe Teardown**: Keep `unlockProductionLocksBeforeDestroy: true` on [`02-master-caf-waf-destroy-sequence-pipeline.yml`](../pipelines/02-master-caf-waf-destroy-sequence-pipeline.yml) so `CanNotDelete` locks are removed cleanly before `terraform destroy`, approve `Destroy_Approval_Gate`, and tear down layers in reverse dependency order (`App-Core` down to `Platform-Governance`).

---

## 7. Validated Reference Library (Official and Community)

- **[Azure DevOps Multi-Stage YAML Pipelines](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/stages)**
- **[Manual Validation Task Reference](https://learn.microsoft.com/en-us/azure/devops/pipelines/tasks/reference/manual-validation-v0)**
- **[HashiCorp Terraform Mock Providers in Tests](https://developer.hashicorp.com/terraform/language/tests/mocking)**
- **[Checkov Terraform Static Analysis](https://www.checkov.io/2.Basics/CLI%20Command%20Reference.html)**
- **[Trivy IaC Misconfiguration Scanning](https://aquasecurity.github.io/trivy/)**

---

[⬅️ Previous: 412. Pipeline Security and Governance](412-AZURE_DEVOPS_PIPELINE_SECURITY_AND_GOVERNANCE.md) | [🏠 Home](../README.md) | [➡️ Next: 421. Observability and Day2 Operations](421-OBSERVABILITY_AND_DAY2_OPERATIONS.md)

---

*Technical Documentation: End-to-End Pipeline Sequence and Compliance Gates | Vision 2026 Architectural Guide*
