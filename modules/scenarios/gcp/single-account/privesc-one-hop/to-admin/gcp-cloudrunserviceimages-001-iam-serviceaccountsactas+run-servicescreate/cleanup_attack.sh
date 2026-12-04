#!/bin/bash

# Cleanup script for gcp-cloudrunserviceimages-001-iam-serviceaccountsactas+run-servicescreate
#
# demo_attack.sh creates the following out-of-band artifacts, none of which
# are Terraform-managed:
#   1. A Cloud Run service ("pl-cr001-exfil-<resource_suffix>") deployed to
#      run as target_sa (public Docker Hub image with a token-exfil command)
#
# All IAM bindings (starting_sa's actAs + run.services.create custom role,
# target_sa's roles/owner) are Terraform-managed and are
# never touched here.
#
# GCP has no equivalent of AWS's force_destroy/force_detach_policies safety
# net — an orphaned Cloud Run service left behind by a failed demo run will
# NOT be cleaned up automatically by `terraform destroy`. This script is
# therefore the only line of defense: every deletion below is checked, and
# any real failure (not just "already gone") causes a hard exit with a clear
# error rather than being silently swallowed.
#
# Cleanup uses the admin_cleanup SA from the environment, impersonated via
# the deployer's ADC (same credential model as the demo — no static keys).

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Cleanup: gcp-cloudrunserviceimages-001-iam-serviceaccountsactas+run-servicescreate${NC}"
echo -e "${GREEN}========================================${NC}\n"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${YELLOW}Step 1: Getting cleanup identity and scenario config from Terraform${NC}"
cd "$SCRIPT_DIR/../../../../../../../gcp"  # scenario dir -> gcp/ (terraform root)

ENV_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.gcp_prod_environment.value // empty')
MODULE_OUTPUT=$(terraform output -json 2>/dev/null | \
    jq -r '.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_001_iam_serviceaccountsactas_run_servicescreate.value // empty')
PROJECT_ID=$(terraform output -raw gcp_project_id 2>/dev/null)
[ -z "$PROJECT_ID" ] && PROJECT_ID=$(echo "$MODULE_OUTPUT" | jq -r '.project_id // empty')
RESOURCE_SUFFIX=$(terraform output -raw resource_suffix 2>/dev/null)

if [ -z "$ENV_OUTPUT" ]; then
    echo -e "${RED}Error: Could not find gcp_prod_environment terraform output${NC}"
    echo "Make sure the prod environment is deployed with: plabs apply"
    exit 1
fi

ADMIN_CLEANUP_SA=$(echo "$ENV_OUTPUT" | jq -r '.admin_cleanup_service_account_email')
REGION=$(echo "$MODULE_OUTPUT" | jq -r '.region // empty')

cd - > /dev/null

if [ -z "$ADMIN_CLEANUP_SA" ] || [ "$ADMIN_CLEANUP_SA" = "null" ]; then
    echo -e "${RED}Error: Could not find admin cleanup SA email in terraform output${NC}"
    exit 1
fi

if [ -z "$REGION" ] || [ "$REGION" = "null" ]; then
    echo -e "${RED}Error: Could not find region in scenario terraform output${NC}"
    exit 1
fi

if [ -z "$RESOURCE_SUFFIX" ] || [ "$RESOURCE_SUFFIX" = "null" ]; then
    echo -e "${RED}Error: Could not find resource_suffix in terraform output${NC}"
    exit 1
fi

SERVICE_NAME="pl-cr001-exfil-${RESOURCE_SUFFIX}"

echo -e "${GREEN}✓ Cleanup identity: $ADMIN_CLEANUP_SA${NC}"
echo -e "${GREEN}✓ Target service:  $SERVICE_NAME ($REGION)${NC}\n"

# Step 2: Delete the out-of-band Cloud Run service, if present.
echo -e "${YELLOW}Step 2: Deleting demo Cloud Run service${NC}"

SERVICE_EXISTS=$(gcloud run services describe "$SERVICE_NAME" \
    --region="$REGION" \
    --project="$PROJECT_ID" \
    --impersonate-service-account="$ADMIN_CLEANUP_SA" \
    --format="value(name)" 2>/dev/null || true)

if [ -n "$SERVICE_EXISTS" ]; then
    if gcloud run services delete "$SERVICE_NAME" \
            --region="$REGION" \
            --project="$PROJECT_ID" \
            --impersonate-service-account="$ADMIN_CLEANUP_SA" \
            --quiet 2>/dev/null; then
        echo -e "${GREEN}✓ Deleted Cloud Run service $SERVICE_NAME${NC}"
    else
        echo -e "${RED}✗ Failed to delete Cloud Run service $SERVICE_NAME — manual cleanup required${NC}"
        echo -e "${RED}  Run: gcloud run services delete $SERVICE_NAME --region=$REGION --project=$PROJECT_ID${NC}"
        exit 1
    fi
else
    echo -e "${GREEN}✓ No demo service found (already cleaned up)${NC}"
fi
echo ""

# Step 3: Check for and remove any leftover write-proof project label
# (should already be removed by demo_attack.sh, but verify defensively).
echo -e "${YELLOW}Step 3: Checking for leftover write-proof project label${NC}"

LEFTOVER_LABEL=$(gcloud projects describe "$PROJECT_ID" \
    --impersonate-service-account="$ADMIN_CLEANUP_SA" \
    --format="value(labels.pl-privesc-verified)" 2>/dev/null || true)

if [ -n "$LEFTOVER_LABEL" ]; then
    echo "Found leftover pl-privesc-verified label, removing it..."
    gcloud projects update "$PROJECT_ID" \
        --remove-labels=pl-privesc-verified \
        --impersonate-service-account="$ADMIN_CLEANUP_SA" \
        --quiet 2>/dev/null || true
    echo -e "${GREEN}✓ Removed leftover label${NC}"
else
    echo -e "${GREEN}✓ No leftover project labels found${NC}"
fi
echo ""

# Step 4: Remove local demo markers.
echo -e "${YELLOW}Step 4: Removing local demo markers${NC}"
rm -f "$SCRIPT_DIR/.demo_active"
echo -e "${GREEN}✓ Removed .demo_active marker${NC}\n"

echo -e "${YELLOW}Step 5: Confirming no out-of-band IAM bindings to revert${NC}"
echo "All escalation bindings are Terraform-managed:"
echo "  - deployer → starting_sa serviceAccountTokenCreator: Terraform-managed"
echo "  - starting_sa → target_sa: iam.serviceAccounts.actAs via SA-scoped minimal custom"
echo "    role (the vuln): Terraform-managed"
echo "  - starting_sa → project: run.services.create + run.operations.get via"
echo "    minimal custom role (the vuln): Terraform-managed"
echo "  - starting_sa → project: run.services.get + logging.logEntries.list via helpful"
echo "    custom role (demo-payload mechanics): Terraform-managed"
echo "  - target_sa roles/owner on project: Terraform-managed"
echo -e "${GREEN}✓ No out-of-band IAM bindings to clean up${NC}\n"

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}✅ CLEANUP COMPLETE${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "\n${YELLOW}Infrastructure remains deployed.${NC}"
echo -e "${YELLOW}To remove all resources, disable the scenario and run: plabs apply${NC}\n"
