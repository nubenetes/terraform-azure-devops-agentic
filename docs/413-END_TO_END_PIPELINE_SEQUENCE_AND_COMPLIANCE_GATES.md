[⬅️ Previous: 412. Pipeline Security and Governance](412-AZURE_DEVOPS_PIPELINE_SECURITY_AND_GOVERNANCE.md) | [🏠 Home](../README.md) | [➡️ Next: 421. Observability and Day2 Operations](421-OBSERVABILITY_AND_DAY2_OPERATIONS.md)

---

# 413. End-to-End Pipeline Sequence and Compliance Gates

---

## 📑 Table of Contents

- [1. Master Orchestration Philosophy](#1-master-orchestration-philosophy)
- [2. Seven-Domain Provisioning DAG](#2-seven-domain-provisioning-dag)
    - [2.1 Forward Dependency Sequence Diagram](#21-forward-dependency-sequence-diagram)
    - [2.2 Stage-by-Stage Execution Contract](#22-stage-by-stage-execution-contract)
- [3. Reverse-Dependency Teardown Sequence](#3-reverse-dependency-teardown-sequence)
    - [3.1 Reverse Destruction Flow Diagram](#31-reverse-destruction-flow-diagram)
- [4. Shift-Left Security and Compliance Gates](#4-shift-left-security-and-compliance-gates)
    - [4.1 Automated Security Scanning Pipeline](#41-automated-security-scanning-pipeline)
    - [4.2 Offline Native Terraform Compliance Testing](#42-offline-native-terraform-compliance-testing)
- [5. Pipeline Asset Inventory](#5-pipeline-asset-inventory)
- [6. Validated Reference Library (Official and Community)](#6-validated-reference-library-official-and-community)

---

## 1. Master Orchestration Philosophy

While every domain folder preserves its standalone provisioning and destroy pipelines for targeted hotfixes, full landing zone deployments require deterministic cross-stack ordering. The root [`pipelines/`](../pipelines/) directory provides three Azure DevOps YAML orchestrators backed by reusable job and step templates:

*   **Zero Secret Exposure**: Every stage authenticates via Workload Identity Federation (`ARM_USE_OIDC: 'true'`) and passes sensitive values strictly through masked `env:` `TF_VAR_secret_*` mappings (`0` CLI `-var secret_*` flags).
*   **Per-Stage Blast-Radius Isolation**: Each domain maintains an isolated `.tfstate` blob and distinct pipeline plan artifact (`plan-<layerKey>`), preventing state locks or naming collisions across concurrent stages.
*   **Shift-Left Quality and Security**: Every validation template embeds `terraform fmt -check`, offline `terraform test` suites, `TFLint`, `Checkov`, and `Trivy` before generating a speculative plan.

## 2. Seven-Domain Provisioning DAG

Defined in [`01-master-caf-waf-provision-sequence-pipeline.yml`](../pipelines/01-master-caf-waf-provision-sequence-pipeline.yml), infrastructure creation enforces strict `dependsOn` chaining with `in(dependencies.<stage>.result, 'Succeeded', 'Skipped')` so engineers can skip optional layers without breaking downstream stages.

### 2.1 Forward Dependency Sequence Diagram

<details>
<summary><b>📊 Click to expand Diagram: Seven-Stage Forward Provisioning Sequence</b></summary>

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

</details>

### 2.2 Stage-by-Stage Execution Contract

Inside every stage, [`jobs-provision-terraform-layer.yml`](../pipelines/templates/jobs-provision-terraform-layer.yml) executes four chained jobs:

1.  **`Validate_<layerKey>`**: Checks out source manifests, initializes backend, runs `terraform validate`, and invokes the shared security and test gates template.
2.  **`Plan_<layerKey>`**: Generates an immutable binary plan (`-out=.../<layerKey>.tfplan`) with environment `.tfvars` and publishes `plan-<layerKey>`.
3.  **`Approve_<layerKey>`**: Pauses on `ManualValidation@0` for `main` branch or `pro` targets (up to 24 hours).
4.  **`Apply_<layerKey>`**: Downloads the reviewed plan artifact and applies the exact diff without drift.

## 3. Reverse-Dependency Teardown Sequence

Defined in [`02-master-caf-waf-destroy-sequence-pipeline.yml`](../pipelines/02-master-caf-waf-destroy-sequence-pipeline.yml), environment decommissioning prevents orphaned Kubernetes Load Balancers, locked Key Vaults, or dangling Private DNS references by executing an explicit reverse graph preceded by a mandatory blast-radius approval gate (`Destroy_Approval_Gate`).

### 3.1 Reverse Destruction Flow Diagram

<details>
<summary><b>📊 Click to expand Diagram: Reverse-Dependency Teardown Pipeline</b></summary>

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

</details>

## 4. Shift-Left Security and Compliance Gates

### 4.1 Automated Security Scanning Pipeline

[`include-caf-waf-security-gates.yml`](../pipelines/templates/include-caf-waf-security-gates.yml) is wired directly into `templates/terraform-validate.yml` (and `.yaml` in `App-Users`) across all seven infrastructure stacks as well as the continuous scheduled audit pipeline [`03-caf-waf-compliance-audit-pipeline.yml`](../pipelines/03-caf-waf-compliance-audit-pipeline.yml):

*   **Code Hygiene**: Enforces canonical formatting via `terraform fmt -check -recursive` and provider lint rules via `tflint --recursive`.
*   **CIS/WAF Policy Checks**: Executes `checkov --framework terraform`, emitting JUnit XML artifacts ingested into Azure DevOps Test Plans via `PublishTestResults@2`.
*   **Misconfiguration Scanning**: Runs `trivy config --severity HIGH,CRITICAL`, operating in advisory mode on `develop` and strict blocking mode (`failOnSecurityFindings: true`) on `main`.
*   **Documentation Integrity**: Nightly audit runs `scripts/validate_mermaid.py` to guarantee zero broken Mermaid architecture diagrams.

### 4.2 Offline Native Terraform Compliance Testing

Five stacks ship declarative [`caf_waf_compliance.tftest.hcl`](../App-Core/terraform-manifests/tests/caf_waf_compliance.tftest.hcl) test suites built with Terraform `mock_provider` blocks, enabling sub-minute offline verification of CAF Management Group naming, non-overlapping Hub/AKS IPAM CIDRs, `Microsoft_DefaultRuleSet 2.1` WAF policies, Multi-AZ spreading (`["1", "2", "3"]`), Cilium eBPF networking, `P2v3` App Service Plans, and 90-day Key Vault retention without cloud credentials.

## 5. Pipeline Asset Inventory

| Pipeline Asset | Purpose | Scope |
| :--- | :--- | :--- |
| [`01-master-caf-waf-provision-sequence-pipeline.yml`](../pipelines/01-master-caf-waf-provision-sequence-pipeline.yml) | End-to-end 7-stage forward deployment orchestrator | Full Ecosystem |
| [`02-master-caf-waf-destroy-sequence-pipeline.yml`](../pipelines/02-master-caf-waf-destroy-sequence-pipeline.yml) | Reverse-dependency teardown with blast-radius gate | Full Ecosystem |
| [`03-caf-waf-compliance-audit-pipeline.yml`](../pipelines/03-caf-waf-compliance-audit-pipeline.yml) | Non-mutating PR and nightly compliance matrix | All 9 TF Roots |
| [`include-caf-waf-security-gates.yml`](../pipelines/templates/include-caf-waf-security-gates.yml) | Shared fmt, `terraform test`, TFLint, Checkov, Trivy | All 7 Stack Validators |
| [`jobs-provision-terraform-layer.yml`](../pipelines/templates/jobs-provision-terraform-layer.yml) | Parameterized Validate, Plan, Approve, Apply chain | Master Provisioning |
| [`jobs-destroy-terraform-layer.yml`](../pipelines/templates/jobs-destroy-terraform-layer.yml) | Parameterized Init and Destroy job template | Master Teardown |

---

## 6. Validated Reference Library (Official and Community)

- **[Azure DevOps Multi-Stage YAML Pipelines](https://learn.microsoft.com/en-us/azure/devops/pipelines/process/stages)**
- **[Manual Validation Task Reference](https://learn.microsoft.com/en-us/azure/devops/pipelines/tasks/reference/manual-validation-v0)**
- **[HashiCorp Terraform Mock Providers in Tests](https://developer.hashicorp.com/terraform/language/tests/mocking)**
- **[Checkov Terraform Static Analysis](https://www.checkov.io/2.Basics/CLI%20Command%20Reference.html)**
- **[Trivy IaC Misconfiguration Scanning](https://aquasecurity.github.io/trivy/)**

---

[⬅️ Previous: 412. Pipeline Security and Governance](412-AZURE_DEVOPS_PIPELINE_SECURITY_AND_GOVERNANCE.md) | [🏠 Home](../README.md) | [➡️ Next: 421. Observability and Day2 Operations](421-OBSERVABILITY_AND_DAY2_OPERATIONS.md)

---

*Technical Documentation: End-to-End Pipeline Sequence and Compliance Gates | Vision 2026 Architectural Guide*
