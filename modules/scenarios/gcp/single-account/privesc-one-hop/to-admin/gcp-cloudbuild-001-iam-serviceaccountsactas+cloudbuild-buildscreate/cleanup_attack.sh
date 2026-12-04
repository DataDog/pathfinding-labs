#!/bin/bash

# Cleanup script for gcp-cloudbuild-001-iam-serviceaccountsactas+cloudbuild-buildscreate
#
# Cloud Build builds are immutable — they cannot be deleted once created.
# This script only cleans up:
#   1. The project label (pl-privesc-verified) written by demo_attack.sh as
#      a roles/owner proof-of-access, if it is still set.
#   2. The .demo_active marker created by demo_attack.sh.
#
# To tear down the entire scenario (SAs, roles, secret), run:
#   plabs destroy   (or: terraform destroy -var="enable_<var>=false")

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
DIM='\033[2m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${YELLOW}Cleaning up gcp-cloudbuild-001 demo artifacts${NC}"

# Retrieve scenario values from Terraform outputs
cd "$SCRIPT_DIR/../../../../../../../gcp"

MODULE_OUTPUT=$(terraform output -json 2>/dev/null | \
    jq -r '.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudbuild_001_iam_serviceaccountsactas_cloudbuild_buildscreate.value // empty')

PROJECT_ID=$(terraform output -raw gcp_project_id 2>/dev/null)
[ -z "$PROJECT_ID" ] && PROJECT_ID=$(echo "$MODULE_OUTPUT" | jq -r '.project_id // empty')

DEPLOYER_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.deployer_email // empty')

ENV_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.gcp_prod_environment.value // empty')
ADMIN_CLEANUP_SA=$(echo "$ENV_OUTPUT" | jq -r '.admin_cleanup_service_account_email // empty')

cd - > /dev/null

CURRENT_ADC=$(gcloud auth list --filter=status:ACTIVE --format='value(account)' 2>/dev/null | head -1)

# Pick the highest-privilege identity available for the cleanup project label write.
# Prefer the admin cleanup SA if available, otherwise fall back to deployer.
if [ -n "$ADMIN_CLEANUP_SA" ]; then
    CLEANUP_IDENTITY="$ADMIN_CLEANUP_SA"
elif [ -n "$DEPLOYER_EMAIL" ]; then
    CLEANUP_IDENTITY="$DEPLOYER_EMAIL"
else
    CLEANUP_IDENTITY=""
fi

# Step 1: Remove the demo proof-of-access project label (if it exists).
if [ -n "$PROJECT_ID" ]; then
    LABEL_CHECK=$(gcloud projects describe "$PROJECT_ID" --format='value(labels.pl-privesc-verified)' 2>/dev/null)
    if [ "$LABEL_CHECK" = "true" ]; then
        echo -e "${DIM}Removing pl-privesc-verified project label...${NC}"
        CURRENT_PROJECT_JSON=""
        if [ -n "$CLEANUP_IDENTITY" ]; then
            CURRENT_PROJECT_JSON=$(gcloud projects describe "$PROJECT_ID" \
                --format=json \
                --impersonate-service-account="$CLEANUP_IDENTITY" 2>/dev/null)
        else
            CURRENT_PROJECT_JSON=$(gcloud projects describe "$PROJECT_ID" --format=json 2>/dev/null)
        fi

        if [ -n "$CURRENT_PROJECT_JSON" ]; then
            CLEANED_JSON=$(echo "$CURRENT_PROJECT_JSON" | jq -c 'del(.labels["pl-privesc-verified"])')
            PUT_TOKEN=""
            if [ -n "$CLEANUP_IDENTITY" ]; then
                PUT_TOKEN=$(gcloud auth print-access-token \
                    --impersonate-service-account="$CLEANUP_IDENTITY" 2>/dev/null)
            else
                PUT_TOKEN=$(gcloud auth print-access-token 2>/dev/null)
            fi
            if [ -n "$PUT_TOKEN" ]; then
                HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' -X PUT \
                    -H "Authorization: Bearer $PUT_TOKEN" \
                    -H "Content-Type: application/json" \
                    -d "$CLEANED_JSON" \
                    "https://cloudresourcemanager.googleapis.com/v1/projects/${PROJECT_ID}")
                if [ "$HTTP_CODE" = "200" ]; then
                    echo -e "${GREEN}✓ Removed pl-privesc-verified project label${NC}"
                else
                    echo -e "${YELLOW}Note: could not remove project label (HTTP $HTTP_CODE) — may already be gone${NC}"
                fi
            fi
        fi
    else
        echo -e "${GREEN}✓ Project label pl-privesc-verified not set (nothing to remove)${NC}"
    fi
else
    echo -e "${YELLOW}Note: could not read PROJECT_ID — skipping label cleanup${NC}"
fi

# Step 2: Remove the .demo_active marker.
if [ -f "$SCRIPT_DIR/.demo_active" ]; then
    rm -f "$SCRIPT_DIR/.demo_active"
    echo -e "${GREEN}✓ Removed .demo_active marker${NC}"
else
    echo -e "${GREEN}✓ .demo_active marker not present (nothing to remove)${NC}"
fi

echo -e "\n${GREEN}✓ Demo artifact cleanup complete${NC}"
echo -e "${YELLOW}Note: Cloud Build builds are immutable and cannot be deleted.${NC}"
echo -e "${YELLOW}      The build submitted during the demo remains in Cloud Build history.${NC}"
echo -e "${YELLOW}      To fully tear down the scenario infrastructure:${NC}"
echo -e "${YELLOW}        plabs destroy (or: terraform destroy)${NC}"
