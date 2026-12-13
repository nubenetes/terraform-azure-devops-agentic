#!/usr/bin/env bash
set -euo pipefail

################################################################################
# Day-0 Foundation Bootstrap Script (Remote Terraform State & Entra OIDC FICs)
# Usage:
#   ./scripts/day0-bootstrap-tfstate-and-oidc.sh --env pro --branch main
#   ./scripts/day0-bootstrap-tfstate-and-oidc.sh --env eng --branch develop --plan-only
################################################################################

ENV="pro"
BRANCH="main"
PLAN_ONLY="false"
MIGRATE_STATE="false"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --env)
      ENV="$2"
      shift 2
      ;;
    --branch)
      BRANCH="$2"
      shift 2
      ;;
    --plan-only)
      PLAN_ONLY="true"
      shift
      ;;
    --migrate-state)
      MIGRATE_STATE="true"
      shift
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/../Day0-Bootstrap/terraform-manifests" && pwd)"
TFVARS_FILE="${ENV}-${BRANCH}branch.tfvars"

if [[ ! -f "${ROOT_DIR}/${TFVARS_FILE}" ]]; then
  echo "Error: Variable file ${ROOT_DIR}/${TFVARS_FILE} not found." >&2
  exit 1
fi

command -v terraform >/dev/null 2>&1 || { echo "Error: terraform CLI required." >&2; exit 1; }
command -v az >/dev/null 2>&1 || { echo "Error: Azure CLI (az) required." >&2; exit 1; }

echo "=== Day-0 Bootstrap: Env=${ENV}, Branch=${BRANCH}, TFVars=${TFVARS_FILE} ==="
cd "${ROOT_DIR}"

terraform init -input=false
terraform validate
terraform test

terraform plan \
  -var="environment=${ENV}" \
  -var="gitbranch=${BRANCH}" \
  -var-file="${TFVARS_FILE}" \
  -out="day0-${ENV}.tfplan"

if [[ "${PLAN_ONLY}" == "true" ]]; then
  echo "Plan-only mode enabled. Skipping apply."
  exit 0
fi

terraform apply -input=false "day0-${ENV}.tfplan"

if [[ "${MIGRATE_STATE}" == "true" ]]; then
  echo "To complete Day-0 state self-migration, uncomment backend \"azurerm\" in providers.tf and run:"
  echo "  terraform init -migrate-state"
fi

echo "=== Day-0 Foundation Bootstrap Completed ==="
