# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.5.0-agentic] - 2026-12-13

**Engineered & Verified by**: **Google Antigravity** using **Gemini 4 Carbon** and **Gemini 4 Hydrogen** (Complete IaC, DevSecOps & SRE Full Lifecycle Coverage: `Day 0` -> `Day 1` -> `Day 2 SRE` -> `Decommission`, **zero AVM modules**).

### Added
- **Day-0 Executable Foundation Bootstrap (`Day0-Bootstrap/`, `scripts/`, `pipelines/00-*`)**:
  - Created the 10th Terraform root `Day0-Bootstrap/terraform-manifests/` backed by custom module `day0_foundation_module` (`03-tfstate-storage.tf`, `04-oidc-identities.tf`): provisions `rg-azuredevops-*`, `sttfstateenterprisepro` (`GZRS` in `pro`, `ZRS` in `eng`, TLS 1.2+, HTTPS-only, pure Entra ID auth `shared_access_key_enabled = false`, 30-day blob/container soft delete + versioning + change feed, optional `CanNotDelete` lock), private `citfstatefilespro` container, User Assigned Managed Identities (`devops_oidc`), non-deprecated `azurerm_federated_identity_credential` (`user_assigned_identity_id`) for Azure DevOps OIDC Service Connections, and RBAC `Storage Blob Data Contributor` assignments.
  - Added `Day0-Bootstrap/terraform-manifests/tests/caf_waf_compliance.tftest.hcl` (6th native `terraform test` suite), idempotent operator script `scripts/day0-bootstrap-tfstate-and-oidc.sh`, and ongoing Day-0 governance pipeline `pipelines/00-day0-bootstrap-foundation-pipeline.yml`.
- **Day-2 SRE Live Cloud Drift Detection & Unified 7-Layer StateOps (`pipelines/04-*`)**:
  - Created `pipelines/04-day2-sre-drift-and-stateops-pipeline.yml` and reusable template `pipelines/templates/jobs-sre-layer-drift-and-stateops.yml`:
    - Scheduled weekday (`cron: '0 5 * * 1-5'`) live Azure drift detection (`terraform plan -detailed-exitcode`) across all 7 CAF/WAF tiers, publishing drift report artifacts and raising Azure DevOps warnings on exit code `2`.
    - Non-mutating `state-list-and-backup` mode (`terraform state list` + `terraform state pull` artifacts).
    - Gated single-layer SRE break-glass surgery (`refresh-only`, `force-unlock`, `state-rm`, `state-import`) with mandatory pre-mutation `terraform state pull` snapshots, `ManualValidation@0` approval gates, OIDC auth, and masked `TF_VAR_` secrets.
- **Extended Compliance Matrix & Documentation**:
  - Added `Day0Bootstrap` (`10th` Terraform root, `6th` `terraform test` suite) to `pipelines/03-caf-waf-compliance-audit-pipeline.yml`.
  - Updated `docs/413`, `docs/151`, `docs/113`, `README.md`, `GEMINI.md`, `.well-known/ai-context.md`, and `CHANGELOG.md` with the Full Lifecycle Mermaid diagram (`76` total Mermaid SVGs) and Day-0/Day-1/Day-2/Decommission runbooks.

## [2.4.2-agentic] - 2026-12-13

**Automated & Verified by**: **Google Antigravity** using **Gemini 4 Carbon** and **Gemini 4 Hydrogen** (Full End-to-End Pipeline Automation of CAF-2026 & WAF-2026 Resources + Dedicated L7 WAF & Pipeline Wiring Diagrams).

### Added & Fixed (End-to-End Pipeline Automation Parity)
- **Terraform Engine Alignment (`1.15.6`)**: Upgraded `TERRAFORM_VERSION` from `1.10.5` to `1.15.6` across all 7 stack `configuration/shared-azure-devops-pipeline-vars.{yml,yaml}` files and `pipelines/{01,02,03}-*.yml` so native `terraform test` (`override_during = plan`) executes uniformly in CI.
- **Complete Variable Groups, Secrets & SSH Key Wiring (`pipelines/01-*`, `02-*`, `jobs-*-terraform-layer.yml`)**:
  - Wired missing secret Library variable groups (`DevOps-appcore`, `DevOps-App-Catalog`, `Wildcard-Certificates`, `DevOps-aks`) and per-stack `shared-azure-devops-pipeline-vars` into every stage of `01-master` and `02-master`.
  - Added required `TF_VAR_secret_appGatewayListenerSecure` (`cert-wildcard-*`), `TF_VAR_secret_aks_kube_config_*`, `TF_VAR_secret_azure_devops_sp`, and `TF_VAR_secret_applink_*` mappings cleanly via `envVars` (`0` CLI `-var secret_*` flags).
  - Added `DownloadSecureFile@1` (`$(AZURE_DEVOPS_LIBRARY_SECURE_FILE)` -> `TF_VAR_ssh_public_key`) on `Stage3_AKS` / `Stage4_Day2Ops` and reverse teardown stages `Reverse3_Day2Ops` / `Reverse4_AKS`.
- **Cross-Stage Hub-to-Spoke Output Wiring & Runtime Controls**:
  - Exported `hub_firewall_private_ip_europe` and `hub_firewall_private_ip_us` in `Shared-Infra/terraform-manifests/outputs.tf` and added `exportHubOutputs` in `jobs-provision-terraform-layer.yml` propagating Hub VNet IDs, Firewall Private IPs, and Private DNS Zone ID maps via `stageDependencies` into `Stage3_AKS`, `Stage5_AppCatalog`, and `Stage6_AppCore`.
  - Exposed runtime CAF/WAF pipeline parameters (`enableSubscriptionAssociations`, `enableAzureFirewall`, `firewallSkuTier`, `enableHubSpokePeering`, `enableForcedTunneling`, `enablePrivateEndpoints`, `enableDiagnosticSettings`, `enableAmbaAlerts`, `enableFinOpsBudgets`, `enableServicePlanAutoscale`, `enableAppServiceZoneBalancing`, `enableResourceLocks`, `runEntraCustomSecurityAttributes`) and removed `-refresh=false` on live `01-master` plans.
  - Added post-apply `AssignEntraCSA_app_core` job (`01-assign-customSecurityAttributes.ps1`) on `Stage6_AppCore` and automated `unlockBeforeDestroy` lock removal (`enable_resource_locks=false`) in `02-master` (`unlockProductionLocksBeforeDestroy: true`).
- **Additional Diagrams (`docs/151`, `docs/413`)**:
  - Added a dedicated **L7 Web Application Firewall v2 (`DRS 2.1` + `BotManager 1.0`) Mermaid Diagram** in `docs/151` Section `4.2` and a **Cross-Stage Hub-to-Spoke Automation Diagram + Stack-to-Pipeline Traceability Matrix** in `docs/413` Section `2.3` (`75` total Mermaid SVGs).

## [2.4.1-agentic] - 2026-12-13

**Refined by**: **Google Antigravity** using **Gemini 4 Carbon** and **Gemini 4 Hydrogen** (Open CAF/WAF Mermaid Diagrams, 3-Era Categorized Delta Inventory & End-to-End Lifecycle Runbook).

### Changed & Added (Documentation Clarity & Lifecycle Traceability)
- **Directly Rendered Open Mermaid Diagrams**: Removed `<details>` collapse wrappers across `README.md` (`3.1`, `3.4`, `12.3`), `docs/151` (`2.1`, `3.1`, `4`, `8`), and `docs/413` (`2.1`, `3.1`), adding a new 5-Pillar Well-Architected diagram (`docs/151`, `README.md` `3.4`) and an End-to-End 6-Phase Lifecycle diagram (`docs/151` Section `8`, `README.md` `12.3`) so all CAF/WAF topology graphs render immediately on GitHub.
- **Categorized Three-Era Change Inventory**: Added `docs/151` Section `7` (`7.1 Three-Era Evolution Matrix` and `7.2 Detailed Change Inventory by Category` A–F) and `README.md` Section `10.2` contrasting the original upstream repository (`v1.8.13`), prior agentic drafts (`v2.0.0`–`v2.1.0-agentic`), and the December 2026 CAF/WAF + agentic audit baseline (`v2.2.0`–`v2.4.1-agentic`).
- **End-to-End Lifecycle Completion Runbook**: Added actionable Phase 0–Phase 5 execution guides across `README.md` `12.3`, `docs/151` Section `8`, and `docs/413` Section `6` covering Remote Backend/OIDC bootstrap, local/PR gates, `develop` (`eng`) deployment, `main` (`pro`) Corp hardening promotion, Day-2 AMBA/FinOps monitoring, and lock-safe reverse teardown.
- **Metadata Synchronization**: Updated `README.md` overview, diagram count badge (`73 Mermaid SVGs`), tier summaries, `docs/113`, `GEMINI.md`, and `.well-known/ai-context.md` to reflect 11 CAF MGs, 9 MG policies, 9 validated Terraform roots, and 5 passing `terraform test` suites.

## [2.4.0-agentic] - 2026-12-13

**Reviewed & Hardened by**: **Google Antigravity** using **Gemini 4 Carbon** and **Gemini 4 Hydrogen** (Full 5-Pillar Microsoft Azure Well-Architected Framework Dec 2026 & CAF Dec 2026 Compliance, **zero AVM modules**).

### Added
- **CAF December 2026 Workload & AI Landing Zone Modernization (`Platform-Governance/`)**:
  - Updated Management Group hierarchy (`11` total MGs) to Microsoft Learn December 2026 **Workload Landing Zones** terminology, adding dedicated `Workload Landing Zones - AI and Data` (`mg-caf-*-lz-ai`, `azure_subscription_landing_zone_ai`) and expanding MG-scoped Policy-as-Code assignments from 5 to **9** (adding `caf-req-rg-cost-tag`, automated `Modify` FinOps `CostCentre` tag inheritance `caf-inh-cost-tag`, `caf-corp-no-pip` Public IP denial on Corp NICs, and `caf-corp-sa-nopub` Storage Public Access audit).
- **Operational Excellence & AMBA Observability (`Shared-Infra`, `AKS`, `App-Core`, `App-Catalog`)**:
  - Added `azurerm_monitor_diagnostic_setting` (`allLogs` & `AllMetrics`) routing telemetry to Log Analytics Workspaces across Hub Azure Firewall, AKS control plane, App-Core (App Gateway, Key Vaults, Backend API), and per-tenant App-Catalog (Key Vaults, Web Apps, App Gateways).
  - Added Azure Monitor Baseline Alerts (`AMBA`): dedicated `azurerm_monitor_action_group` (`use_common_alert_schema = true`) and `azurerm_monitor_metric_alert` rules covering AKS CPU/memory (`>85%`), App Gateway `UnhealthyHostCount` (`>0`), Backend HTTP 5xx (`>5`), and Service Plan CPU (`>85%`).
- **Cost Optimization & FinOps Governance (`Shared-Infra`, `AKS`, `App-Core`, `App-Catalog`)**:
  - Added `azurerm_consumption_budget_subscription` in `Shared-Infra` and `azurerm_consumption_budget_resource_group` across `AKS`, `App-Core`, and per-tenant `App-Catalog` with multi-threshold alerts (`80%` Actual, `100%` Actual, `110%` Forecasted).
  - Enriched FinOps/WAF `local.tags` across all modules with `WorkloadName`, `BusinessCriticality`, `DataClassification`, and `OpsCommitment`.
- **Performance Efficiency & Reliability Pillars (`App-Core`, `App-Catalog`, `Shared-Infra`, `AKS`)**:
  - Added `azurerm_monitor_autoscale_setting` on App-Core and per-tenant App-Catalog Service Plans (`>75%` CPU scale-out, `<30%` CPU scale-in) and auto-tiered `effective_agw_min_capacity` (`2` instances in `pro` for zero-cold-start Edge resilience; `0` in `eng`).
  - Added Microsoft Defender for Resource Manager (`Arm` / `PerApiCall` in `Shared-Infra`) and opt-in `CanNotDelete` `azurerm_management_lock` resources on Production Hub VNets, AKS Log Analytics Workspaces, Key Vaults, and Storage Accounts (`enable_resource_locks = false` by default for CI teardown safety).
- **Documentation & Tests**:
  - Updated `docs/151-CAF_2026_AND_WAF_COMPLIANCE_ARCHITECTURE.md` with full 5-pillar Azure Well-Architected Framework + L7 WAF disambiguation, December 2026 CAF AI Landing Zone diagram, and verified AMBA/FinOps official references.
  - Extended all 5 `tests/caf_waf_compliance.tftest.hcl` suites to assert the 11-MG / 9-policy CAF hierarchy, FinOps budgets, AMBA alerts, diagnostics, and Service Plan autoscaling.

## [2.3.0-agentic] - 2026-12-13

**Reviewed & Hardened by**: **Google Antigravity** using **Gemini 4 Carbon** and **Gemini 4 Hydrogen** (CAF-2026 & Azure WAF 2026 Compliance Architecture, **zero AVM modules**).

### Added
- **Tier 0 CAF-2026 Platform Governance Stack (`Platform-Governance/`)**:
  - Created custom in-house module `modules/caf_management_groups_module` (`03-management-groups.tf`, `04-policy-assignments.tf`) implementing a 10-node Azure CAF Management Group hierarchy (`Platform`, `Identity`, `Management`, `Connectivity`, `Landing Zones`, `Corp`, `Online`, `Sandbox`, `Decommissioned`), optional subscription associations, and 5 MG-scoped Azure Policy guardrails (with <=24-character assignment names for Azure API compliance).
  - Added 4 environment `.tfvars` matrices (`{eng,pro}-{developbranch,mainbranch}.tfvars`), Azure DevOps `configuration/*.yml` variable groups, `templates/terraform-{validate,plan,apply,destroy}.yml`, and `01-terraform-provision-platform-governance-pipeline.yml` / `02-terraform-destroy-platform-governance-pipeline.yml`.
- **Shared-Infra Hub-Spoke & Centralized Private DNS Backbone (`modules/sharedinfra_hub_network_module`)**:
  - Added regional Hub VNets (`10.100.0.0/22` Europe, `10.101.0.0/22` US), Zero-Trust NSGs, zonal NAT Gateway (`availability_zones[0]`), opt-in Multi-AZ Azure Firewall + Firewall Policy (`enable_azure_firewall = false`), and 6 centralized Private Link DNS zones (`blob`, `dfs`, `vaultcore`, `documents`, `postgres`, `sites`).
- **Master End-to-End Sequenced Pipelines & Security Gates (`pipelines/`)**:
  - Created `pipelines/templates/include-caf-waf-security-gates.yml` (`terraform fmt -check`, `terraform test`, `tflint`, `checkov` w/ JUnit publishing, `trivy config`) integrated across all 7 stack `terraform-validate.{yml,yaml}` templates.
  - Created `pipelines/templates/jobs-provision-terraform-layer.yml`, `pipelines/templates/jobs-destroy-terraform-layer.yml`, and rewrote the 3 master orchestrators (`01-master-caf-waf-provision-sequence-pipeline.yml`, `02-master-caf-waf-destroy-sequence-pipeline.yml`, `03-caf-waf-compliance-audit-pipeline.yml`) with strict 7-stage forward & reverse DAGs, OIDC federation, and zero plaintext `-var secret_*` CLI flags (`env: TF_VAR_secret_*` only).
- **Native Terraform Test Suites (`tests/caf_waf_compliance.tftest.hcl`)**:
  - Added offline `mock_provider` plan-mode compliance test suites across `Platform-Governance`, `Shared-Infra`, `AKS`, `App-Catalog`, and `App-Core`.
- **Vision 2026 Architecture & Pipeline Documentation**:
  - Added `docs/151-CAF_2026_AND_WAF_COMPLIANCE_ARCHITECTURE.md`, `docs/413-END_TO_END_PIPELINE_SEQUENCE_AND_COMPLIANCE_GATES.md`, root `AGENTS.md`, and `.markdownlint-cli2.yaml`; updated bidirectional navigation links and implemented evidence in `docs/{141,211,311,314,412,421}`.

### Changed & Hardened (Azure WAF 2026 Pillars)
- **WAF Policy & Edge TLS (`App-Core`, `App-Catalog`)**: Migrated inline App Gateway WAF blocks to dedicated `azurerm_web_application_firewall_policy` (`Prevention` mode, `OWASP Microsoft_DefaultRuleSet 2.1`, `Microsoft_BotManagerRuleSet 1.0`, custom `TRACE`/`TRACK` rule), `AppGwSslPolicy20220101S` (`TLSv1_2` min), Multi-AZ zones `["1","2","3"]`, explicit `GatewayManager` `65200-65535` NSG rule, `snet-pe` `/27`, `snet-webapps` `/27`, and opt-in Private Endpoints (`37-private-endpoints.tf`, `21-private-endpoints.tf`).
- **Compute, App Service, Storage & Key Vault (`Shared-Infra`, `AKS`, `App-Core`, `App-Catalog`)**: Upgraded default App Service Plans to `P2v3` (`App-Core`) / `P1v3` (`App-Catalog`), enabled `GZRS` in `App-Core` `pro-mainbranch.tfvars`, enabled Blob Versioning + Change Feed + 14-day soft delete, 90-day Key Vault soft-delete retention + production purge protection + optional RBAC (`enable_client_keyvault_rbac`), parameterized Defender tier (`Standard` in `pro`), and enabled AKS Multi-AZ `["1","2","3"]`, `local_account_disabled = true`, Cilium CNI, and optional CNI Overlay (`aks_network_plugin_mode`).
- **Repository Hygiene**: Removed unnecessary `DOCKER_REGISTRY_SERVER_*` keys inside `azurerm_linux_web_app.app_settings` across `App-Core` (`17-`, `18-`, `19-`, `20-`) and `App-Catalog` (`11-`) caught during `terraform test` (`azurerm` v4 runtime rejection fix).

## [2.2.1-agentic] - 2026-12-13

### Changed
- **`App-Catalog` Lowercase Naming & Key Vault 24-Char Guards**:
  - Updated `variable "Enterprise_product"` default in `App-Catalog/terraform-manifests/variables.tf` from `"App-Catalog"` to `"catalog"`, resolving uppercase violations on Azure File Shares (`08-file-share.tf`) and 28-character Key Vault name overflows (`13-key-vault.tf`).
  - Added `lower(...)` guards to `azurerm_storage_share.fs_appanalysis` (`App-Catalog/.../08-file-share.tf`) and `azurerm_storage_container.appcore` (`App-Core/.../07-storage-account.tf`), and guarded `azurerm_key_vault.App-Catalog_keyvault` with `trimsuffix(substr(lower(...), 0, 24), "-")`.
  - Updated `App-Catalog` Application Gateway backend pool (`12-app-gateway.tf`) to bind directly to `azurerm_linux_web_app.App-Catalog[each.key].default_hostname`.

### Security
- **100% Plaintext `-var secret_*` CLI Flag Elimination**: Migrated all remaining active `-var secret_*=...` CLI parameters across `App-Catalog`, `App-Core`, `Day2-ops`, and `Shared-Infra` pipeline templates (`terraform-plan.yml`, `terraform-destroy.yml`, `terraform-import.yml`) and `boilerplates/` into masked `TF_VAR_secret_*` task `env:` blocks, achieving full parity with `README.md` Section 9.1 and `docs/325-ZERO_TRUST_AND_PIPELINE_SECURITY.md`.

### Fixed
- **Documentation Cross-Links (`docs/214-TERRAFORM_MODERNIZATION_GUIDE.md`)**: Fixed 3 outdated relative file references to point to `sharedinfra_microsoft_defender_cloud/05-microsoft-defender.tf`, `App-Core/terraform-manifests/providers.tf`, and `Day2-ops/terraform-manifests/providers.tf`.

## [2.2.0-agentic] - 2026-12-13

### Added
- **Cosmos DB PoC Stack Completion (`App-Core/poc-cosmosdb-mongo`)**: Added missing root `providers.tf` (aligned with `>= 1.9.0`, `azurerm ~> 4.0`, `azuread ~> 3.0`, `kubernetes ~> 2.32.0`, `random ~> 3.6.2`, `time ~> 0.12.0`), `locals.tf`, and child module scaffolding (`modules/appcore_module/{provider.tf,02-variables.tf,03-locals.tf,04-resource-group.tf,40-outputs.tf}`), plus updated legacy `10.40.25.0/24` defaults to `10.10.0.0/24` so all 8 Terraform root configurations validate cleanly.
- **Parameterized Non-Overlapping AKS IPAM (`AKS`)**: Exposed `aks_vnet_cidr` (`10.240.0.0/16`), `aks_api_server_subnet_cidr` (`10.240.0.0/28`), `aks_nodes_subnet_cidr` (`10.240.32.0/19`), `aks_pods_subnet_cidr` (`10.240.64.0/19`), `aks_service_cidr` (`10.0.0.0/19`), and `aks_dns_service_ip` (`10.0.0.10`) in `AKS/terraform-manifests/variables.tf` and `sharedinfra_aks_module/02-variables.tf`, eliminating `ServiceCidrOverlapExistingVnetCidr` and hub-spoke collisions against `10.10.0.0/24`.
- **Parameterized `azure_subscription_manualinfra`**: Replaced hardcoded zeroed `subscription_id` values on the `azurerm.manualinfra` provider alias across `AKS`, `Shared-Infra`, `App-Catalog`, `App-Core`, `App-Core/poc-cosmosdb-mongo`, and `Day2-ops`.
- **AI Model Provenance & Portal Indexing**: Documented the full model lineage since repository creation across `README.md`, `docs/121-PROVENANCE_AND_LEGAL.md`, `docs/113-ARCHITECTURE_2026_AGENTIC.md`, `GEMINI.md`, and `.well-known/ai-context.md` (**Gemini 2.5 Pro**, **Gemini 2.5 Flash**, **Google NotebookLM**, and **Claude Opus 4.8** on upstream docs/IPAM; **Gemini 3.8 Flash** in Google Antigravity for `v2.0.0-agentic`–`v2.1.0-agentic`; **Gemini 4 Carbon** and **Gemini 4 Hydrogen** in Google Antigravity for `v2.2.0-agentic`), and added the `https://nubenetes.com/videos/` index reference in `README.md`.

### Changed
- **DNS Child-Zone Double-Prefix Guard (`AKS`, `Shared-Infra`, `App-Catalog`, `App-Core`)**: Updated `eng-developbranch.tfvars` and `pro-developbranch.tfvars` to set `dns_child_zone = "eng"`, relaxed branch validation to accept both `"eng"` and legacy `"deng"`, wired `var.dns_child_zone` in `Shared-Infra/terraform-manifests/main.tf` and `AKS/terraform-manifests/main.tf`, and added a `startswith(..., "d")` guard in child `locals.tf` so `ddeng.enterprise.com` can never occur.
- **Lowercase Azure Resource & Container Registry Naming**: Standardized lowercase hostnames, registry usernames, and `client_names` (`"enterprise"`, `enterprisecatalogcr.azurecr.io`, `enterprisecorecr.azurecr.io`, `enterprisedevtestcr.azurecr.io`, `pushgateway-devtest.enterprise.com`) across 28 `.tfvars` files and standardized `STORAGE_ACCOUNT_NAME: 'sttfstateenterprisepro'` across all 6 `shared-azure-devops-pipeline-vars` files.

### Fixed
- **Microsoft Built-In Global GUIDs Restored**:
  - `Shared-Infra` (`05-microsoft-defender.tf`): Bound `azurerm_subscription_policy_assignment.va-auto-provisioning` to built-in policy `/providers/Microsoft.Authorization/policyDefinitions/13ce0167-8ca6-4048-8e6b-f996402e3c1b` (*Configure machines to receive a vulnerability assessment provider*).
  - `App-Core` (`15-app-register-service-principals.tf`, `11-app-register-front-spa.tf`, `12-app-register-back-api.tf`): Declared `azuread_service_principal.keyvault` and `azuread_service_principal.storage` (`AzureAD ~> 3.0` `client_id` + `use_existing = true`) and restored `AzureKeyVault` and `AzureStorage` `user_impersonation` OBO `required_resource_access` blocks.
  - `Day2-ops` (`02-helm-kubeapps.tf`, `providers.tf`) & `App-Core` (`providers.tf`): Restored AKS AAD Server application ID `6dae42f8-4368-4678-94ff-3960e28e3630` for Kubeapps `oauth2-proxy` `--resource` and `kubelogin` documentation comments.
  - `Integration-Service` (`07-createAppRegister.ps1`, `05-appRegisterApiPermissions-createRG.ps1`, `02-createRG-createSA-createAppRegister.ps1`): Restored Microsoft Graph (`00000003-0000-0000-c000-000000000000`), `User.Read` (`e1fe6dd8-ba31-4d61-89e7-88639da4683d`), and documented Graph application Role GUIDs.
- **Azure DevOps Pipeline Paths & Secrets**: Corrected `FOLDER_WITH_TERRAFORM_FILES` in `AKS`, `App-Users`, `Day2-ops`, and `Shared-Infra` to include the stack subdirectory; moved `secret_appGatewayListenerSecure` in `App-Catalog/templates/terraform-plan.yml` and `App-Core/templates/terraform-plan.yml` into masked `TF_VAR_secret_appGatewayListenerSecure` `env:` entries with lowercase certificate names; removed hardcoded `00000000-...` subscription `-var` flags from all 5 `terraform-destroy.yml` templates; and fixed the relative template path in `App-Catalog/boilerplates/terraform-apply-with-external-script-mongoImport.yml`.
- **Corrupted `127.0.0.1` CIDRs & Versions**: Restored RFC 1918 and link-local ranges in `Day2-ops/terraform-manifests/helm/kubecost/values.yaml`, fixed loopback VNet CIDRs in `cli-integrate-app-service-with-app-gateway.sh` (`10.10.0.0/16` / `10.10.0.0/24`) and `Integration-Service/README.md`, and restored `jdk-11.0.14.1%2B1` and `org.jdom:jdom2:2.0.6.1` in `Integration-Service/licenses/SOUP-list.txt`.
- **IPAM Documentation Alignment**: Reconciled `docs/141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md` with the parameterized `10.240.0.0/16` AKS topology and added the missing `📑` marker to `docs/121-PROVENANCE_AND_LEGAL.md` Table of Contents.

### Security
- **Full Git History Anonymization Audit**: Purged residual non-synthetic contact numbers, third-party organization identifiers, and truncated token fragments from the complete commit and tag history via `git-filter-repo`.

## [2.1.0-agentic] - 2026-10-24

### Added
- **Environment `.tfvars` Configuration Matrix Restoration (36 `.tfvars` Files — 100% Origin Parity)**:
  - Restored all 36 environment `.tfvars` files (`*-developbranch.tfvars` and `*-mainbranch.tfvars`) with 100% byte-for-byte parity from the origin repository across `Shared-Infra/terraform-manifests/` (4), `AKS/terraform-manifests/` (4), `Day2-ops/terraform-manifests/` (4), `App-Catalog/terraform-manifests/` (10), and `App-Core/terraform-manifests/` (14).
  - Updated root `.gitignore` and nested `.gitignore` files (`Day2-ops`, `App-Users`, `App-Users-Config`, `Integration-Service`) so deterministic environment `.tfvars` matrices are tracked by Git while local `*.auto.tfvars` remain ignored.
  - Declared `variable "dns_child_zone"` with branch-aware validation in `Shared-Infra/terraform-manifests/variables.tf` and `AKS/terraform-manifests/variables.tf` and `variable "azure_subscription"` in `App-Catalog/terraform-manifests/variables.tf` to eliminate undeclared-variable warnings when loading `-var-file`.
- **Declarative Terraform 1.9+ / 1.15+ / 1.16+ Capabilities (`check`, `removed`, Cross-Variable `validation`)**:
  - Added continuous health `check` blocks across `Shared-Infra/terraform-manifests/main.tf` (`dns_zone_delegation_health`), `AKS/terraform-manifests/main.tf` (`aks_cluster_regional_deployment`), `App-Users/terraform-manifests/07-azuread-internal-users.tf` (`entra_verified_domains`), `App-Catalog/terraform-manifests/main.tf` (`appcatalog_regional_deployment`), and `App-Core/terraform-manifests/main.tf` (`appcore_regional_deployment_health`).
  - Added declarative `removed` blocks in `Shared-Infra` (`05-microsoft-defender.tf`) and `AKS` (`01-main.tf`) to safely retire deprecated `azurerm_security_center_auto_provisioning`, `azurerm_security_center_subscription_pricing.mdc_containerregistry`, `azurerm_resource_provider_registration.aks_cluster`, and `random_pet.aksrandom` resources from state without destructive operations.
  - Added `App-Catalog/terraform-manifests/outputs.tf` exposing regional module outputs using modern `[0]` indexing.
  - Added Azure Recovery Services Vault (`azurerm_recovery_services_vault`), `azurerm_backup_policy_file_share`, `azurerm_backup_container_storage_account`, and `azurerm_backup_protected_file_share` in `App-Catalog` (`08-file-share.tf`) to enforce file share backup governance.
  - Added optional Zero-Trust MFA `azuread_conditional_access_policy` in `App-Users` (`12-conditional-access-policy.tf`) controlled by `var.enable_conditional_access_policy`.
  - Added `provider.tf` with explicit `required_version` and `required_providers` constraints across all child modules (`sharedinfra_microsoft_defender_cloud`, `sharedinfra_dns_module`, `sharedinfra_managed_prometheus`, `sharedinfra_aks_module`, `day2_ops_module`, `appanalysis_module`, `appcore_module`, and `dns_top_level_domain_module`).
- **Enhanced Mermaid Diagram Quality Auditor (`scripts/validate_mermaid.py`)**:
  - Added validation for decision/rhombus nodes (`ID{"..."}`) against the 24-character line-length limit and dotted relationship chaining (`-.->` with `&`).

### Changed
- **Complete AzureRM v4.0 Schema Modernization**:
  - Configured `resource_provider_registrations = "none"` across all `provider "azurerm"` blocks in `Shared-Infra`, `AKS`, `Day2-ops`, `App-Users`, `App-Catalog`, `App-Core`, and `terraform-sandbox` (replacing deprecated `skip_provider_registration = true`).
  - Migrated AKS cluster and all 4 node pools (`default`, `infra`, `ml-jobs`, `poc-autoscaler`, `spot`) from `enable_auto_scaling = true` to `auto_scaling_enabled = true`, migrated `api_server_access_profile.vnet_integration_enabled = true` to `virtual_network_integration_enabled = true`, removed deprecated `public_network_access_enabled` and `managed = true` on `azurerm_kubernetes_cluster`, and migrated `web_app_routing.dns_zone_id` to `dns_zone_ids = [...]`.
  - Upgraded default `kubernetes_version` in `Shared-Infra` and `AKS` from retired `1.26.3` to `1.30`.
  - Migrated Storage Account flags to `https_traffic_only_enabled = true`, `min_tls_version = "TLS1_2"`, and `allow_nested_items_to_be_public = true` (where public blob containers are provisioned).
  - Migrated `azurerm_storage_container` and `azurerm_storage_share` in `App-Catalog` and `App-Core` from deprecated `storage_account_name` to `storage_account_id`, and replaced deprecated `.resource_manager_id` references on `azurerm_storage_container` with `.id`.
  - Migrated Key Vault RBAC flags from `enable_rbac_authorization` to `rbac_authorization_enabled` across `App-Catalog` and `App-Core`, shortened `"kv-wildcards-enterprise"` (23 chars) in `Day2-ops` (`main.tf`, `101-k8s-skooner.tf`), and guarded client Key Vault names with `substr(lower(...), 0, 24)` to enforce the 24-character limit.
  - Removed deprecated `soft_delete_enabled = false` from `azurerm_recovery_services_vault` in `App-Catalog` (`08-file-share.tf`), and migrated `azurerm_log_analytics_workspace` from deprecated `local_authentication_disabled = true` to `local_authentication_enabled = false` across `App-Catalog` (`19-log-analytics-workspace.tf`) and `App-Core` (`35-log-analytics-workspace.tf`).
  - Migrated all 8 `azurerm_linux_web_app` resources in `App-Catalog` (`11-app-service.tf`) and `App-Core` (`17-`, `18-`, `19-`, `20-`) from removed `docker_image` + `docker_image_tag` to `docker_image_name = "${image}:${tag}"` and `docker_registry_url` inside `application_stack`, and hardened `ftps_state` from `"AllAllowed"` to `"Disabled"`.
  - Upgraded Application Gateway WAF `firewall_mode` from `"Detection"` to `"Prevention"`, migrated `enable_http2 = true` to `http2_enabled = true`, replaced versioned Key Vault certificate secret IDs with `versionless_secret_id` for automatic rotation, and attached health probes in `App-Core` (`21-app-gateway.tf`) and `App-Catalog` (`12-app-gateway.tf`).
  - Migrated Cosmos DB PoC (`29-cosmosdb-mongodb.tf`) from `enable_automatic_failover = true` to `automatic_failover_enabled = true`, upgraded `mongo_server_version` from `"4.2"` to `"7.0"`, and replaced deprecated `connection_strings[0]` with `primary_mongodb_connection_string`.
  - Added mandatory `name = "default"` attribute to `azurerm_security_center_contact` in `Shared-Infra` (`05-microsoft-defender.tf`).
- **Complete Microsoft Entra ID (AzureAD v3.0) Schema Modernization**:
  - Migrated all `.application_id` references on `azuread_application` and `azuread_service_principal` resources and data sources to `.client_id` across `Day2-ops`, `App-Catalog`, and `App-Core`.
  - Updated `azuread_application_password` resources in `Day2-ops`, `App-Catalog`, and `App-Core` to use `application_id = azuread_application.<name>.id` instead of removed `application_object_id`.
  - Updated `azuread_application_pre_authorized` in `App-Core` (`12-app-register-back-api.tf`) to use `application_id = ...id` and `authorized_client_id = ...client_id`.
  - Updated `azuread_user`, `azuread_group`, and `azuread_service_principal` references in Azure RBAC role assignments, AKS admin groups, Kubernetes RBAC bindings, and group memberships to use `.object_id` (raw GUID) rather than `.id` (Graph resource URI).
- **MongoDB Atlas v1.25+ & Kubernetes/Helm Provider Modernization**:
  - Upgraded `mongodb_atlas_mongodbversion` defaults to `"7.0"` and wired `mongo_db_major_version = var.mongodb_atlas_mongodbversion` and `retain_backups_enabled = true` into `mongodbatlas_advanced_cluster` across `App-Catalog` and `App-Core`.
  - Upgraded `kubelogin` exec plugin configurations in `Day2-ops` and `App-Core` from removed `client.authentication.k8s.io/v1beta1` to `client.authentication.k8s.io/v1` and fixed bare `"AzurePublicCloud"` CLI arguments to `"--environment", "AzurePublicCloud"`.
  - Removed broken `ansible/ansible` provider from `Day2-ops/terraform-manifests/providers.tf` and `main.tf`.
  - Replaced archived `hashicorp/template` (`data "template_file"`) in `App-Core` with Terraform's native `templatefile()` function and replaced static expired SAS timestamps with `time_rotating` (30-day rotation).

### Fixed
- **Critical Terraform Logic & Resource Bugs**:
  - **Shared-Infra (`05-microsoft-defender.tf`)**: Fixed invalid capitalized `data "azurerm_policy_Set_definition"`, replaced placeholder `00000000-...` role definition ID with `role_definition_name = "Security Admin"`, and split `Severity == "High"` and `Severity == "Medium"` into separate `rule_set` blocks (OR logic instead of impossible AND logic).
  - **AKS (`sharedinfra_aks_module`)**: Fixed `acr_name` local expression, added missing `Network Contributor` role assignment on the pods subnet (`14-rbac.tf`), replaced fragile `data.azuread_service_principal.webapprouting` display-name lookup with direct exported `web_app_routing_identity[0].object_id`, and normalized `Enterprise` namespace to RFC 1123 lowercase `enterprise`.
  - **Day2-ops (`day2_ops_module`)**: Removed duplicate `00000000-0000-0000-0000-000000000000` `required_resource_access` blocks in Grafana, Kubeapps, and Skooner app registrations; replaced hardcoded placeholder tenant IDs in OIDC issuer URLs with `${data.azuread_client_config.current.tenant_id}`; moved OIDC secrets to `set_sensitive`; and added `restartPolicy: Never` to `job-nodeselector-appspool002-appanalysis-demo.yml`.
  - **App-Users (`terraform-manifests` & `App-Users-Config`)**: Fixed copy-paste bug in `06-locals.tf` line 117 (`load_yaml_internal_users`), fixed duplicate-email `for_each` key collisions for external users across multiple environments/roles (`03-`, `09-`, `10-`, `80-`), wired up `app-analysis_admin` and `app-analysis_users` group memberships (`02-`, `08-`), fixed invalid YAML anchor syntax (`role: &role001 admin`) in `50-external-users-mainbranch.yaml`, and deduplicated usernames in `30-internal-users-mainbranch.yaml`.
  - **App-Catalog (`appanalysis_module`)**: Fixed multi-region hostname collision bug in `11-app-service.tf` and `12-app-gateway.tf` where `${var.location_code}` was omitted from backend pool FQDNs and `SERVICE_METRICS_PLATFORM_LIST_COMPONENT1_VALUE`, included `${var.location_code}` in the Application Gateway Key Vault name (`13-key-vault.tf`), and guarded `base64decode(var.secret_aks_kube_config_*)` in `providers.tf` (`App-Catalog`, `App-Core`, and `Day2-ops`) against `"value"` placeholders.
  - **App-Core (`appcore_module`)**: Fixed `retention_monthly` copy-paste bug in `10-file-share-clients-backup-policy.tf` (was using `var.backup_policy_retention_weekly`) and wrapped `retention_monthly` in a conditional `dynamic "retention_monthly"` block when `backup_policy_retention_monthly == 0`; added missing `local.azure_portal_url_with_resource_group` in `03-locals.tf` (fixing undeclared local crash in `40-outputs.tf`); fixed `app-analysis_viewer_fqdn` URLs in `03-locals.tf` and `11-app-register-front-spa.tf`; updated `client_names` validation (`<= 12` chars, case-insensitive) and `lower(...)` storage container and Kubernetes resource naming for `"Enterprise"` in `02-variables.tf`, `08-storage-account-clients.tf`, and `32-k8s.tf`; fixed `secret_namespace` in `32-k8s.tf`; and guarded EULA/Privacy PDF blob uploads in `08-storage-account-clients.tf` with `fileexists(...)` fallback content.
- **Azure DevOps Pipelines & Integration-Service Remediation**:
  - Upgraded all pipeline templates from `TerraformInstaller@0` / `TerraformTaskV3@3` / `KubernetesManifest@0` to `TerraformInstaller@1` / `TerraformTaskV4@4` / `KubernetesManifest@1` and `TERRAFORM_VERSION: '1.10.5'`, added mandatory `customCommand: 'output'` to `TerraformTaskV4@4` custom output tasks across `AKS`, `App-Users`, `App-Catalog/boilerplates`, and `App-Core/boilerplates`, and standardized `workingDirectory: '$(FOLDER_WITH_TERRAFORM_FILES)'` across `terraform-state*.yml` and `terraform-force-unlock.yml` templates.
  - Replaced invalid `trigger: - manual` syntax with `trigger: none` across 20 pipeline definitions.
  - Fixed `06-users-list-pr-to-remote-branch` in `App-Users` and `App-Core` (wrapped loose `PowerShell@2` task in `jobs:` -> `steps:`), fixed `WITH_WITH` variable name typo across `App-Users`, `App-Catalog`, and `App-Core`, and removed secret-leaking `bash: env` / `powershell: 'ls env:'` steps across all pipelines.
  - Fixed `Integration-Service` template paths, renamed invalid hyphenated Azure DevOps job/variable identifiers (`createIntegrationServiceExe`, `integrationServiceRelease`), fixed Jinja2 syntax bugs and missing semicolons in `innoSetupScript.j2`, and replaced the corrupted `jdk-127.0.0.1%2B1` JRE download URL with valid Eclipse Temurin 17 (`jdk-17.0.7%2B7`).
- **Documentation Integrity & Vision 2026 Governance Compliance**:
  - Removed accidental `<br/>` corruptions outside Mermaid diagrams in `docs/343-MONGODB_ATLAS_MODERNIZATION.md` (`mongodbatlas_advanced_cluster`, `auto_scaling_disk_gb_enabled`) and `docs/411-AZURE_DEVOPS_PIPELINES_ORCHESTRATION.md`.
  - Brought `docs/113-ARCHITECTURE_2026_AGENTIC.md`, `docs/214-TERRAFORM_MODERNIZATION_GUIDE.md`, `docs/325-ZERO_TRUST_AND_PIPELINE_SECURITY.md`, and `docs/343-MONGODB_ATLAS_MODERNIZATION.md` into 100% `GEMINI.md` compliance with `## 📑 Table of Contents`, strict numerical header hierarchies, `## 📚 Validated Reference Library (Official and Community)`, and deduplicated footers.
  - Updated technical references in `docs/214`, `docs/323`, `docs/341`, `docs/342`, `docs/911`, `docs/999`, and `docs/121`.

## [2.0.0-agentic] - 2026-09-03

### Added
- **Agentic PoC & Reference Architecture Baseline**: Complete modernization by **Antigravity Gemini 3.8 Flash agent** as an untested proof-of-concept and blueprint.
- **In-Depth Terraform Stacks Incompatibility Analysis**: Added comprehensive documentation and architectural diagrams explaining why HashiCorp Terraform Stacks is unavailable on this architecture (HCP SaaS lock-in, CI/CD pipeline conflict, imperative script interleaving, data sovereignty).
- **Native Mermaid Architecture Visualizations**: Replaced binary media with 6 rich Mermaid diagrams in `README.md` and `docs/` (Global Architecture, DevSecOps Multi-Stage Flow, State Dependency Graph, Zero-Trust OIDC Identity Flow, Stacks Comparison, MongoDB Atlas Topology).
- **New Modernization Documentation Suite**: Added `docs/113-ARCHITECTURE_2026_AGENTIC.md`, `docs/214-TERRAFORM_MODERNIZATION_GUIDE.md`, `docs/325-ZERO_TRUST_AND_PIPELINE_SECURITY.md`, and `docs/343-MONGODB_ATLAS_MODERNIZATION.md`.

### Changed
- **Terraform Core Upgrade**: Modernized `required_version` across all root manifests and modules to `>= 1.9.0, < 2.0.0` (targeting 1.10+ / 1.15+ standards).
- **AzureRM Provider v4.x Migration**: Upgraded `hashicorp/azurerm` from `~> 3.62.1` to `~> 4.0`. Removed deprecated `prevent_deletion_if_contains_resources` blocks from provider configurations and updated storage accounts to enforce `min_tls_version = "TLS1_2"`.
- **Microsoft Entra ID (AzureAD) v3.x Migration**: Upgraded `hashicorp/azuread` from `~> 2.39.0` to `~> 3.0` for full Microsoft Graph API v1.0 compliance.
- **MongoDB Atlas Advanced Cluster Modernization**: Migrated all database clusters from deprecated `mongodbatlas_cluster` to `mongodbatlas_advanced_cluster` with `replication_specs`, `region_configs`, `electable_specs`, and continuous cloud backup.
- **Kubernetes Provider Upgrade**: Upgraded `hashicorp/kubernetes` from `~> 2.21.1` to `~> 2.32.0`.
- **Azure DevOps Pipeline Security Hardening**: 
  - Upgraded 29 pipeline runner configurations from deprecated `ubuntu-20.04` to `ubuntu-latest` (Ubuntu 24.04 LTS).
  - Eliminated plaintext `-var secret_...` CLI parameters in favor of masked `TF_VAR_` environment variables.
  - Added Workload Identity Federation (OIDC) support via `ARM_USE_OIDC: "true"`.
- **Media Asset Exclusion**: Excluded 1.4 GB of legacy binary media files (`videos/`, `audio/`, `slides/`, `infographic/`) to keep repository agile, lightweight (<20 MB), and focused on code.

## [1.8.13] - 2026-06-19

### Changed
- **Anonymization Notice Promoted to a Numbered Section**: Moved the "Network and Access Anonymization Notice" out of the document header into a dedicated, numbered **`## 3. Network and Access Anonymization Notice`** section placed right before *Document Inventory*, with a matching Table of Contents entry. Every subsequent section, subsection, TOC anchor, and in-body `Section X.Y` cross-reference was renumbered in cascade (old `3..15` → `4..16`).
- **Notice Readability**: Reformatted the notice so each VNet, subnet, and whitelist resource and its CIDR appears on its own nested bullet, instead of packing multiple CIDRs into single prose lines.

### Fixed
- **Broken Internal Anchors**: Fixed four pre-existing broken internal links in `README.md` by aligning their anchors and section numbers to the real target headings (the `2.1` Start-Here entry, `7.4` Global Environment and Subscription Matrix, `10.2` Master Ecosystem Inventory and Deployment Order, and `9.5.1` Cluster Autoscaler). All 108 internal anchor links now resolve.

## [1.8.12] - 2026-06-19

### Added
- **"Why These Ranges?" IPAM Rationale**: New section in `docs/141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md` explaining why each address block (RFC 1918 private space, RFC 5737 documentation ranges, RFC 1122 loopback, and `0.0.0.0/0`) is the standard, safe choice for published demos and Proof-of-Concept repositories, plus a new "How to Change the Values for a Real Deployment" section and an RFC 5737 reference in the validated library.

### Changed
- **Network IPAM Anonymization Scheme (Functional & Deployable)**: Replaced the non-functional `127.0.0.1/x` loopback placeholders — left over from a previous blanket anonymization pass — with a two-tier, **anonymized-but-deployable** addressing scheme modeled on the original architecture. Every Terraform manifest is now valid and `plan`-able as-is, while no value reveals or collides with a real production network.
    - **Private networks (RFC 1918, functional)**:
        - **Shared core VNet** for `App-Core`, `App-Catalog`, `Day2-ops`, and `Shared-Infra`: `10.10.0.0/24` (with `10.20.0.0/24` kept commented as the second-region/environment alternative). Workload subnets are `10.10.0.0/26` for App-Core and `10.10.0.0/27` for the other stacks.
        - **AKS VNet** `10.0.0.0/8`: API server subnet `10.1.0.0/28`, node subnet `10.0.32.0/19`, pod subnet `10.0.64.0/19`.
        - **AKS service plane**: `service_cidr = 10.0.0.0/19` (kept non-overlapping with the node/pod subnets, as Azure CNI requires) and `dns_service_ip = 10.0.0.10`.
    - **Public access points (non-routable placeholders)**:
        - AKS `authorized_ip_ranges` → `198.51.100.0/24` (RFC 5737 "TEST-NET-2" documentation range) and `0.0.0.0/32` — commented examples that must be replaced with real egress IPs before enabling public API access.
        - `mongodb_atlas_cidr_block` → `0.0.0.0/0` (intentionally open for the PoC; lock down for any non-demo use).
    - **Comment & illustration consistency**: Updated the `sipcalc` split-network comment blocks, the AKS "default network settings" notes, the example `# vpc_cidr` annotations, and the commented UDR `address_prefix` to match the new values, so every illustrative comment is internally consistent with the deployed defaults.
- **Anonymization Notice (README)**: Rewrote the root `README.md` "Network and Access Anonymization Notice" to accurately describe the implemented two-tier scheme, document that every value is a `variables.tf` default meant to be overridden via `.tfvars`, and explain why the chosen ranges are safe to publish.
- **141 IPAM Guide Reconciliation**: Reworked the strategy, IPAM reference matrix (now "Anonymized vs Recommended Values" with the real repo values), Golden Rule, subnetting logic, and authorized-IP sections of `docs/141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md` to match the implemented scheme instead of the previous loopback-obfuscation narrative.
- **Hostname Casing Consistency**: Standardized the DNS parent zone and Azure Container Registry hostnames to lowercase across all manifests, configuration files and documentation, aligning with DNS and container-registry naming conventions and removing casing inconsistencies between files.

### Fixed
- **Terraform PoC Manifest Integrity**: Restored malformed HCL blocks in the Cosmos DB PoC manifests (`App-Core/poc-cosmosdb-mongo/terraform-manifests/outputs.tf` and `variables.tf`). Two `output` blocks and two `variable` declarations had lost their header/value lines, which broke HCL parsing for that stack. The whole repository now parses cleanly with `terraform fmt`.
- **Documentation Link Accessibility**: Fixed broken relative links in `docs/111`, `docs/131`, and `docs/324` (an incorrect relative path to `.well-known/ai-context.md` and two references using outdated document numbering), restoring 100% link resolution across the docs.

## [1.8.11] - 2026-06-18

### Changed
- **Media Asset Normalization**: Renamed all 42 media files in `slides/`, `audio/`, and `videos/` to start with a double-digit sequential number prefix to ensure uniqueness and clean resource indexing.
- **Documentation Standards Alignment**: Removed the emoji from the Infographic Gallery header in the root `README.md` to enforce the pure-text header governance mandate.
- **Start Here Section Expansion**: Consolidated the four newly added PDF presentations into section 2.1, adding enriched text detailing their individual purposes, target audiences, and differences.
- **Link Quality Assurance**: Updated all internal and relative links across the repository's Markdown documents to reflect the normalized filenames, verifying 100% link accessibility.

## [1.8.10] - 2026-06-13

### Added
- **Master Architectural Summary**: Integrated a new comprehensive PDF presentation (`01_Master_Architectural_Summary_Azure_DevOps_Blueprint_2026.pdf`) generated by NotebookLM. This document serves as the primary technical overview of the entire Vision 2026 ecosystem, synthesizing all 49 architectural infographics into a single, high-fidelity summary.

## [1.8.9] - 2026-06-13

### Added
- **Global Infographic Expansion**: Integrated 7 additional high-fidelity blueprints from the `tmp15` inventory, reaching a total of 49 architectural visualizations:
    - **Azure DevOps Secure Infrastructure Governance and Permissions**: Deep-dive into RBAC and security boundaries.
    - **Cloud Secrets Vault Governance Playbook**: Advanced secret management strategies.
    - **App-Core Variable Management Engine**: Variable flow and transformation logic.
    - **The Vision 2026 Variable Engine**: Strategic variable architecture.
    - **Cloud Infrastructure Pipeline Lifecycle Blueprint**: End-to-end pipeline stages.
    - **Cloud Infrastructure Pipeline Logic**: Internal pipeline execution patterns.
    - **Infrastructure Orchestration Azure DevOps Pipeline Template Blueprint**: Reusable pipeline templates.

## [1.8.8] - 2026-06-12

### Added
- **Orchestration Flow Expansion**: Integrated a new high-fidelity blueprint from the `tmp14` inventory, reaching a total of 42 architectural visualizations:
    - **Global Configuration Pipeline Variable Flow**: A deep-dive into the deterministic flow of variables across global orchestration layers.

## [1.8.7] - 2026-06-12

### Added
- **Global Infographic Expansion**: Integrated 6 additional high-fidelity blueprints from the `tmp13` inventory, reaching a total of 41 architectural visualizations:
    - **Multi-Tenant Identity Governance Infographic (AE Title)**
    - **Managed AKS Cluster Certificate Bridge Workflow**
    - **Cloud Infrastructure Global Variable Architecture Vision**
    - **Strategic Architecture Roadmap Evolution**
    - **Enterprise Architecture AKS Modernization Roadmap**
    - **Database Roadmap Evolution and Architecture Shift (Cosmos DB)**
- **Extended Roadmap Gallery**: Reorganized the future evolution category to include the new domain-specific roadmaps for AKS and Database modernization.

## [1.8.6] - 2026-06-12

### Changed
- **IPAM Alignment**: Synchronized the "IPAM Reference Matrix" in `docs/141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md` with the "Representative Allocation Patterns" declared in the `README.md` header to ensure architectural consistency.
- **Topology Refinement**: Updated recommended production CIDRs (10.0.0.0/16, 10.1.0.0/16, 10.240.0.0/16) to reflect the Hub-and-Spoke and AKS networking standards of the blueprint.

## [1.8.5] - 2026-06-12

### Fixed
- **Documentation Standards**: Added missing bottom navigation bar to `docs/141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md` to comply with the project's Dual Navigation mandate.

### Changed
- **Header Integration**: Added a direct strategic link to the Architecture Adoption Guide from the "Network and Access Anonymization Notice" in the root `README.md`.

## [1.8.4] - 2026-06-12

### Added
- **Architecture Adoption and IPAM Guide**: Integrated a new strategic manual (`docs/141-ARCHITECTURE_ADOPTION_AND_IPAM_GUIDE.md`) to facilitate the de-obfuscation of the repository's network CIDRs.
- **De-Obfuscation Strategy**: Formally documented the "IPAM Reference Matrix" and the "Golden Rule" for variable injection via `.tfvars` to ensure safe real-world implementations.
- **Developer Utility**: Provided a safe find-and-replace command for reverting hardcoded UDR loopback placeholders to standard internet routes.

## [1.8.3] - 2026-06-12

### Changed
- **Roadmap Consolidation**: Reordered the infographic gallery to move the high-fidelity enterprise blueprint and the AI-assisted roadmap to the final "Future Roadmap and Evolution" category.
- **Sequential Renumbering**: Updated all 35 architectural blueprints to maintain a clean numerical sequence (1-35) following the structural correction.

## [1.8.2] - 2026-06-12

### Added
- **Expanded Infographic Collection**: Integrated 6 new high-fidelity blueprints from the `tmp12` inventory, reaching a total of 35 architectural visualizations:
    - **Vision 2026 Enterprise Infrastructure Blueprint (High-Fidelity)**
    - **Shared Infrastructure Ecosystem**
    - **Cloud Governance, RBAC and Subscriptions**
    - **Identity-Driven Infrastructure Automation (OAuth 2.0)**
    - **Infrastructure State Command Center (.tfstate Logic)**
    - **Infrastructure Automation Roadmap 2026 (AI-Assisted IaC)**

### Changed
- **Advanced Gallery Categorization**: Restructured the root `README.md` infographic gallery into 8 specialized strategic categories to improve architectural discoverability and accommodate the growing collection.
- **UI/UX Optimization**: Refined the gallery layout to eliminate formatting gaps between dropdowns and ensured sequential numbering across all 35 blueprints.

## [1.8.1] - 2026-06-11

### Added
- **Orchestration and Operations Blueprints**: Integrated two new high-fidelity infographics from the `tmp11` inventory:
    - **Blueprint 21**: Cloud Infrastructure Orchestration Engine (Azure DevOps Pipelines).
    - **Blueprint 22**: Post-Deployment Infrastructure Operations Hierarchy (Day 2 Ops).
- **Gallery Expansion**: Updated the categorized gallery to include these new deep-dives within the Infrastructure Pillars section, expanding the total collection to 29 blueprints.

## [1.8.0] - 2026-06-11

### Added
- **Global Infographic Gallery**: Integrated 13 additional high-fidelity infographics from the temporary inventory, expanding the collection to 27 architectural visualizations.
- **Categorized Visual Experience**: Reorganized the root `README.md` infographic section into four strategic clusters:
    - **Strategic Vision**: High-level blueprints and executive summaries.
    - **Infrastructure Pillars**: Low-level technical anatomy and deep-dives into Networking, Identity, and Compute.
    - **IaC Engine**: Variables orchestration, tfvars flow, and module composition strategies.
    - **Future Evolution**: Roadmap focusing on Terraform Stacks.
- **Master Gallery Toggle**: Implemented a "Show All" master dropdown to allow simultaneous viewing of all 27 blueprints, improving architectural assimilation.

## [1.7.7] - 2026-06-10

### Added
- **Infrastructure Evolution Blueprint**: Integrated a new high-fidelity infographic focusing on Terraform Stacks and Module Versioning strategies within the Vision 2026 framework.

## [1.7.6] - 2026-06-10

### Added
- **Module Orchestration Blueprints**: Integrated two new high-fidelity infographics comparing Composite vs. Atomic Terraform module strategies and orchestration architecture.

## [1.7.5] - 2026-06-10

### Security
- **Network Anonymization Notice**: Integrated a comprehensive security notice in the root `README.md` header, documenting the anonymization of CIDR ranges, VNet addresses, and access whitelists to protect architectural confidentiality.

## [1.7.4] - 2026-06-10

### Added
- **Detailed .tfvars Blueprints**: Integrated three new high-fidelity infographics focused on the Terraform variable engine and environment configuration flow.

### Changed
- **Performance Optimization**: Consolidated all infographics in `docs/213-TERRAFORM_ENVIRONMENT_CONFIGURATION_AND_TFVARS_INVENTORY.md` into an expandable dropdown to mitigate network latency and improve page load experience.
- **Documentation Scaling**: Expanded the root `README.md` blueprint collection to 11 distinct architectural visualizations.

## [1.7.3] - 2026-06-10

### Added
- **High-Fidelity Blueprints**: Integrated new architectural infographics from the Vision 2026 collection, including a Strategy Blueprint and a Spanish edition for broader accessibility.

### Changed
- **Documentation Layout**: Consolidated all architectural blueprints into an expandable dropdown section in the root `README.md` to enhance readability and prioritize technical content.

## [1.7.2] - 2026-06-09

### Changed
- **Global Asset Normalization**: Completed the removal of Spanish accents from all asset filenames (videos) to ensure universal compatibility across all operating systems and web browsers.

## [1.7.1] - 2026-06-09

### Changed
- **Asset Normalization**: Renamed newly integrated video assets to remove Spanish accents from filenames, ensuring better cross-platform compatibility and resolving potential URI encoding issues.

## [1.7.0] - 2026-06-09

### Added
- **High-Fidelity Architectural Blueprints**: Integrated a new series of high-resolution infographics covering high-level blueprints, low-level technical anatomy, and DevSecOps patterns, all accessible via a new collapsible gallery in the root `README.md`.
- **Domain-Specific Technical Assets**:
    - **App-Core and App-Catalog**: Added comprehensive video guides and technical blueprints (PDF) for the core application and service registry modules.
    - **DNS and Networking Deep-Dives**: Integrated new IaC video summaries and technical presentations focused on the decoupling of DNS infrastructure and module-specific orchestration.

## [1.6.0] - 2026-06-09

### Added
- **Hybrid Integration Assets**: Integrated new technical assets for the Integration Service, including a universal connector architecture blueprint (PDF) and video guides (MP4) in both English and Spanish, covering AppLink signaling and legacy connectivity patterns.

## [1.5.0] - 2026-06-09

### Added
- **Networking and DNS Technical Assets**: Integrated new NotebookLM-generated high-fidelity assets, including a dynamic infrastructure blueprint (PDF) and technical video summaries (MP4) in both English and Spanish, covering Hub-Spoke and DNS orchestration.

## [1.4.0] - 2026-06-08

### Added
- **GitFlow Development Model**: Added a high-fidelity visualization of the Azure DevOps GitFlow model (`azure-devops-gitflow-based-devel-model-shared-infra.png`) across Shared Infrastructure and AKS documentation tiers.

### Changed
- **App Service Observability**: Updated the App Service Log Stream screenshot (`log-stream-in-azure-app-service-debugconsole.png`) with an improved, correctly cropped version for better visual clarity.

## [1.3.0] - 2026-06-08

### Added
- **AI Usage Clarification**: Formally documented the distinction between the **human-crafted code base** (Terraform, YAML, scripts) and the **AI-enhanced documentation** (README, docs inventory, NotebookLM). This ensures transparency regarding technical provenance.

### Changed
- **Provenance Documentation**: Updated `docs/121-PROVENANCE_AND_LEGAL.md` and the root `README.md` to reflect the repository's "Human-Crafted" quality benchmark for core engineering logic.

## [1.2.0] - 2026-06-08

### Added
- **Repository Engineering Metrics (v2)**: Integrated advanced repository analytics into the root `README.md`, including a new dedicated column for `.tfvars` Data Orchestration files.
- **Enhanced Data Visualization**: Updated Mermaid distribution charts to reflect the growth of the codebase and the complexity of the environment configuration layer (535 total files).
- **Orchestration Layer Visibility**: Formally recognized the `.tfvars` configuration files as a core architectural pillar in the repository metrics.

### Changed
- **Metric Recalculation**: Updated global counts for `App-Core`, `Identity`, and `Day2 Ops` modules to include recent architectural expansions and documentation assets.

## [1.1.0] - 2026-06-08

### Added
- **NotebookLM Technical Assets**: Integrated high-fidelity AI-generated video summaries and technical slides to the core documentation.
- **Data Orchestration Infographic**: Added a new visual blueprint for environment configuration and `.tfvars` orchestration in `docs/213-TERRAFORM_ENVIRONMENT_CONFIGURATION_AND_TFVARS_INVENTORY.md`.
- **Categorized Learning Series**: Structured the `README.md` to include categorized technical deep-dives for Identity, MLOps, and Infrastructure Engine logic.

### Changed
- **Documentation Restructuring**: Reorganized the Strategic Presentations section in the root `README.md` for better discoverability and technical narrative.

## [1.0.1] - 2026-06-08 (Deprecated/Internal)
*(Merged into 1.1.0)*

---

## [1.0.0] - 2026-06-07

### Added
- **Enterprise IaC Baseline**: End-to-end infrastructure automation for Azure (AKS, App Service, Networking, Cosmos DB) using Terraform.
- **CI/CD Orchestration**: Standardized Azure DevOps pipelines for deployment, destruction, and state management across all modules.
- **Identity and Governance**: Implemented Entra ID integration, RBAC structures, and automated identity governance (Groups, Roles, CAP).
- **Environment Parity**: Automated configuration via anonymized `.tfvars` for consistent ENG (DEV/QA/UAT) and PRO environments.
- **Architectural Documentation**: Comprehensive "Vision 2026" guide including Mermaid diagrams and deep-dive technical manuals.

### Changed
- **Terminology Harmonization**: Unified product names, module identifiers, and container registry standards (`enterpriseappcr`).
- **Standardization**: Aligned all manifests and documentation with the Vision 2026 Architectural Guide.

### Fixed
- **UI/UX Optimization**: Implemented collapsible blocks for large-scale architectural diagrams to improve documentation readability.

### Security
- **Data Hardening**: Full anonymization of organizational identifiers, execution timestamps, and sensitive metadata across all assets.
- **Zero-Trust Architecture**: Enforced Managed Identities (MSI), OIDC Workload Identity, and compound identity trust patterns.
- **Infrastructure Security**: Integrated Azure RBAC for Key Vault/Storage access and enforced HTTPS/VNet-integration defaults.
