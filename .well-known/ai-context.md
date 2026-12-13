# 🤖 AI-Agent Engineering Rules (.well-known/ai-context)

> *This file provides rapid semantic context for AI coding agents (Google Antigravity, Gemini CLI, GitHub Copilot, Cursor).*

## 🤖 AI Model Provenance
- **Upstream Baseline (`nubenetes/terraform-azure-devops`)**: Human-crafted AzureRM v3 codebase; Vision 2026 documentation and IPAM alignment assisted by **Gemini 2.5 Pro**, **Gemini 2.5 Flash**, **Google NotebookLM**, and **Claude Opus 4.8**.
- **Agentic Generation (`v2.0.0-agentic`–`v2.1.0-agentic`)**: Created and modernized to Terraform `>= 1.9`, AzureRM `~> 4.0`, AzureAD `~> 3.0`, and MongoDB Atlas `~> 1.25.0` by **Gemini 3.8 Flash** in **Google Antigravity**.
- **Real-Azure Readiness Review (`v2.2.0-agentic`–`v2.2.1-agentic`)**: Full 8-stack validation, AKS `10.240.0.0/16` IPAM de-confliction, Entra ID/Defender GUID restoration, and pipeline/naming hardening reviewed and remediated by **Gemini 4 Carbon** and **Gemini 4 Hydrogen** in **Google Antigravity**.
- **CAF-2026 & Azure WAF 2026 Compliance (`v2.3.0-agentic`)**: Added Tier 0 `Platform-Governance/` (custom `caf_management_groups_module`, zero AVM), Hub-Spoke & Private DNS (`Shared-Infra`), standalone WAF Policy `DRS 2.1` + `BotManager 1.0`, Multi-AZ & Private Endpoints, `TFLint`/`Checkov`/`Trivy` pipeline gates, 7-layer forward/reverse `pipelines/` orchestrators, and 5 native `terraform test` suites with **Gemini 4 Carbon** and **Gemini 4 Hydrogen** in **Google Antigravity**.
- **Azure Well-Architected Framework (5 Pillars, Dec 2026) & CAF Dec 2026 Full Compliance (`v2.4.0-agentic`–`v2.4.2-agentic`)**: Upgraded `Platform-Governance/` to 11 MGs (`Workload Landing Zones`, `lz_ai`) + 9 MG policies, added Defender for ARM (`PerApiCall`), Azure Monitor Diagnostic Settings, AMBA Action Groups & Metric Alerts, FinOps monthly subscription & per-RG budgets (`80%`/`100%`/`110%`), Capacity Resilience Service Plan autoscaling, Production zero-cold-start Edge `agw_min_capacity = 2`, opt-in `CanNotDelete` locks, rendered CAF/WAF Mermaid diagrams, 3-era delta matrix, and complete end-to-end Azure Pipeline automation (`TERRAFORM_VERSION: '1.15.6'`, cross-stage `exportHub` wiring, secret variable groups, Entra CSA post-apply hook, and `unlockBeforeDestroy`) with **Gemini 4 Carbon** and **Gemini 4 Hydrogen** in **Google Antigravity**.
- **Complete Day-0 -> Day-1 -> Day-2 SRE -> Decommission Lifecycle (`v2.5.0-agentic`)**: Added `Day0-Bootstrap/` (`day0_foundation_module` for `GZRS` remote state & OIDC FICs + 6th `terraform test` suite), `scripts/day0-bootstrap-tfstate-and-oidc.sh`, `pipelines/00-day0-bootstrap-foundation-pipeline.yml`, and `pipelines/04-day2-sre-drift-and-stateops-pipeline.yml` (weekday live cloud `-detailed-exitcode` drift detection + gated 7-layer break-glass StateOps) with **Gemini 4 Carbon** and **Gemini 4 Hydrogen** in **Google Antigravity**.

## 🎯 Global Architecture Pattern
- **Project Structure**: Consolidated Monorepo with a Hub-Spoke network topology.
- **Compute Split**: Business containers in **Azure App Service**, Machine Learning in **AKS**.
- **Network Rule**: 100% Private Link enforced. 0 public inbound ports.
- **Identity Rule**: Use Workload Identity (OIDC) exclusively. No static secrets.

## 🛠 Coding Standards (The DRY Logic Engine)
1. **Intelligence Hub**: All complex values (Naming, IP Math, Tags) must reside in `locals.tf`.
2. **Naming Rule**: 
   - **Engineering**: Must use the `d` prefix (e.g., `stdnedev`, `rg-dnedev`).
   - **Production**: No prefix (e.g., `stnepro`).
3. **Module Sourcing**: Use **Relative Paths** (`source = "../modules/..."`). Do NOT use Git Tags.
4. **Hybrid Signaling**: Refer to the **AppLink** pattern for all cloud-to-onprem connectivity.

## 💾 State Governance
- Storage Account: `sttfstateenterprisepro`.
- Partitioning: Per-module isolation (e.g., `sharedinfra-mainbranch-pro.tfstate`).
- Access: Private Link + Lease Locking.

## 🏁 Operational Commands
- Use the standard `terraform-plan.yml` templates for validation.
- All automation scripts are in the `DevSecOps Scripts Inventory` within the README.
