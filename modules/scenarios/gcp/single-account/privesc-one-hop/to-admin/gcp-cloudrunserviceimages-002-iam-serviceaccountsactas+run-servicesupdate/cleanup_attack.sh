#!/bin/bash

# Cleanup script for gcp-cloudrunserviceimages-002-iam-serviceaccountsactas+run-servicesupdate
#
# The demo HIJACKS the terraform-managed victim Cloud Run service by swapping
# its image/command to an attacker payload. This script restores the victim to
# its benign original (the public Cloud Run "hello" image, no command/env
# override) so the scenario can be re-run. It does NOT destroy terraform
# resources — `plabs destroy` does that.
#
# Credential model: impersonate the admin cleanup SA (falls back to target_sa,
# which holds roles/owner). No static keys.

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${GREEN}GCP-CLOUDRUNIMAGES-002 cleanup — restoring the victim service image${NC}\n"

cd "$SCRIPT_DIR/../../../../../../../gcp"
MODULE_OUTPUT=$(terraform output -json 2>/dev/null | \
    jq -r '.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudrunserviceimages_002_iam_serviceaccountsactas_run_servicesupdate.value // empty')
ENV_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.gcp_prod_environment.value // empty')
cd - > /dev/null

if [ -z "$MODULE_OUTPUT" ]; then
    echo -e "${RED}Error: Could not find terraform output (is the scenario deployed?)${NC}"; exit 1
fi

VICTIM_SERVICE=$(echo "$MODULE_OUTPUT" | jq -r '.victim_service_name')
TARGET_SA_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.target_sa_email')
REGION=$(echo "$MODULE_OUTPUT" | jq -r '.region')
PROJECT_ID=$(echo "$MODULE_OUTPUT" | jq -r '.project_id')
ADMIN_CLEANUP_SA=$(echo "$ENV_OUTPUT" | jq -r '.admin_cleanup_service_account_email // empty')

IMP="$ADMIN_CLEANUP_SA"
if [ -z "$IMP" ] || [ "$IMP" = "null" ]; then IMP="$TARGET_SA_EMAIL"; fi

echo "Victim service: $VICTIM_SERVICE"
echo "Restoring as:   $IMP"
echo ""

if gcloud run services update "$VICTIM_SERVICE" \
        --image="us-docker.pkg.dev/cloudrun/container/hello" \
        --clear-env-vars --command="" --args="" \
        --region="$REGION" --project="$PROJECT_ID" \
        --impersonate-service-account="$IMP" --quiet >/dev/null 2>&1; then
    echo -e "${GREEN}✓ Victim service restored to the benign hello image${NC}"
else
    echo -e "${YELLOW}! Could not restore the victim image automatically.${NC}"
    echo "  Restore manually (as an owner/admin identity):"
    echo "  gcloud run services update $VICTIM_SERVICE --image=us-docker.pkg.dev/cloudrun/container/hello \\"
    echo "    --clear-env-vars --command='' --args='' --region=$REGION --project=$PROJECT_ID"
fi

rm -f "$SCRIPT_DIR/.demo_active"
echo -e "\n${GREEN}Cleanup complete. Run 'plabs destroy' to tear down the scenario infrastructure.${NC}"
