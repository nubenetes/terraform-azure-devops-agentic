# Agent Instructions: Enterprise Cloud Infrastructure (Agentic Blueprint)

Canonical AI governance and engineering instructions for `nubenetes/terraform-azure-devops-agentic` are maintained in [GEMINI.md](./GEMINI.md) and [.well-known/ai-context.md](./.well-known/ai-context.md).

## Key Operational Mandates
- **Repository Scope**: Keep all agentic CAF-2026 and Azure WAF 2026 modernization changes inside this repository (`/home/inafev/github/terraform-azure-devops-agentic`), leaving the upstream human-tested baseline (`nubenetes/terraform-azure-devops`) untouched.
- **Custom In-House Modules (No AVM)**: Preserve `./modules/*` modular patterns; do not introduce `Azure/avm-*` external registry dependencies.
- **Zero-Trust CI/CD & Secretless Auth**: Enforce `ARM_USE_OIDC = true`, masked `TF_VAR_secret_*` variables (`0` plaintext CLI `-var secret_*` flags), and automated `TFLint`, `Checkov`, `Trivy`, and `terraform test` compliance gates.
- **7-Tier Deployment Order**: `Platform-Governance` -> `Shared-Infra` -> `App-Users` -> `AKS` -> `Day2-ops` -> `App-Catalog` -> `App-Core` (orchestrated end-to-end under `pipelines/`).
- **Documentation & Verification**: Follow all Vision 2026 rules in [GEMINI.md](./GEMINI.md) and verify Mermaid diagrams (`python3 scripts/validate_mermaid.py`) and offline tests before pushing.
