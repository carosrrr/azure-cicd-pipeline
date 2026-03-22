#!/bin/bash
# ============================================================
# Post-Deploy Validation
# ============================================================
# Verifies that Terraform-deployed resources actually exist
# in Azure after apply. Runs as part of the CI/CD pipeline.
# ============================================================

set -e

ENVIRONMENT=${1:-"dev"}
echo "================================================"
echo "  Post-Deploy Validation: $ENVIRONMENT"
echo "================================================"
echo ""

# Get outputs from Terraform
RG_NAME=$(terraform output -raw resource_group_name 2>/dev/null)
SA_NAME=$(terraform output -raw storage_account_name 2>/dev/null)

PASS=0
FAIL=0

check() {
    local description=$1
    local command=$2

    if eval "$command" > /dev/null 2>&1; then
        echo "  [PASS] $description"
        PASS=$((PASS + 1))
    else
        echo "  [FAIL] $description"
        FAIL=$((FAIL + 1))
    fi
}

# Run checks
echo "--- Resource Group ---"
check "Resource Group exists: $RG_NAME" \
    "az group show --name $RG_NAME"

echo ""
echo "--- Storage Account ---"
check "Storage Account exists: $SA_NAME" \
    "az storage account show --name $SA_NAME --resource-group $RG_NAME"

check "Storage Account uses TLS 1.2" \
    "az storage account show --name $SA_NAME --resource-group $RG_NAME --query 'minimumTlsVersion' -o tsv | grep -q TLS1_2"

check "Storage Account has no public blob access" \
    "az storage account show --name $SA_NAME --resource-group $RG_NAME --query 'allowBlobPublicAccess' -o tsv | grep -q false"

echo ""
echo "--- Log Analytics ---"
check "Log Analytics Workspace exists" \
    "az monitor log-analytics workspace list --resource-group $RG_NAME --query '[0].name' -o tsv"

# Summary
echo ""
echo "================================================"
echo "  Results: $PASS passed, $FAIL failed"
echo "================================================"

if [ $FAIL -gt 0 ]; then
    echo "  VALIDATION FAILED"
    exit 1
else
    echo "  ALL CHECKS PASSED"
    exit 0
fi
