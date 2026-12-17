#!/bin/bash

# Cleanup script for gcp-inframanager-001-iam-serviceaccountsactas+config-deploymentscreate
#
# Cleans up (as the admin cleanup SA, impersonated per-command):
#   1. The Infrastructure Manager deployment created by demo_attack.sh
#   2. The attacker Terraform staged in the GCS source bucket (tf-poc/)
#   3. The IM artifacts + tf-state objects in the artifacts bucket
#   4. The roles/owner IAM binding added for starting_sa (on-container mutation)
#   5. The .demo_active marker
#
# The buckets themselves are Terraform-managed (force_destroy) — this script
# removes only the demo-created OBJECTS, never the buckets.
#
# The out-of-band roles/owner binding is the only artifact GCP has no
# force_destroy equivalent for, so this script is its only line of defense.
#
# To tear down the entire scenario (SAs, roles, buckets, secret), run:
#   plabs destroy   (or: terraform destroy)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
DIM='\033[2m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${YELLOW}Cleaning up gcp-inframanager-001 demo artifacts${NC}"

cd "$SCRIPT_DIR/../../../../../../../gcp"

MODULE_OUTPUT=$(terraform output -json 2>/dev/null | \
    jq -r '.gcp_single_account_privesc_one_hop_to_admin_gcp_inframanager_001_iam_serviceaccountsactas_config_deploymentscreate.value // empty')

PROJECT_ID=$(terraform output -raw gcp_project_id 2>/dev/null)
[ -z "$PROJECT_ID" ] && PROJECT_ID=$(echo "$MODULE_OUTPUT" | jq -r '.project_id // empty')
STARTING_SA_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.starting_sa_email // empty')
REGION=$(echo "$MODULE_OUTPUT"            | jq -r '.region // empty')
IM_LOCATION=$(echo "$MODULE_OUTPUT"       | jq -r '.im_location // empty')
SOURCE_BUCKET=$(echo "$MODULE_OUTPUT"     | jq -r '.source_bucket // empty')
ARTIFACTS_BUCKET=$(echo "$MODULE_OUTPUT"  | jq -r '.artifacts_bucket // empty')
RESOURCE_SUFFIX=$(terraform output -raw resource_suffix 2>/dev/null)

ENV_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.gcp_prod_environment.value // empty')
ADMIN_CLEANUP_SA=$(echo "$ENV_OUTPUT" | jq -r '.admin_cleanup_service_account_email // empty')

cd - > /dev/null

[ -z "$IM_LOCATION" ] || [ "$IM_LOCATION" = "null" ] && IM_LOCATION="$REGION"
DEPLOYMENT_ID="pl-im001-pwn-${RESOURCE_SUFFIX:-demo}"

# Pick cleanup identity: prefer admin SA, fall back to deployer ADC.
if [ -n "$ADMIN_CLEANUP_SA" ] && [ "$ADMIN_CLEANUP_SA" != "null" ]; then
    CLEANUP_ARGS="--impersonate-service-account=$ADMIN_CLEANUP_SA"
    echo "Cleanup identity: $ADMIN_CLEANUP_SA"
else
    CLEANUP_ARGS=""
    echo "Cleanup identity: your active ADC (admin cleanup SA not found in outputs)"
fi
echo ""

# Step 1: Delete the IM deployment.
if [ -n "$PROJECT_ID" ] && [ -n "$IM_LOCATION" ]; then
    DEP_EXISTS=$(gcloud infra-manager deployments describe "$DEPLOYMENT_ID" \
        --project="$PROJECT_ID" \
        --location="$IM_LOCATION" \
        $CLEANUP_ARGS \
        --format="value(name)" 2>/dev/null)
    if [ -n "$DEP_EXISTS" ]; then
        echo -e "${DIM}Deleting IM deployment: $DEPLOYMENT_ID (location $IM_LOCATION)...${NC}"
        if gcloud infra-manager deployments delete "$DEPLOYMENT_ID" \
                --project="$PROJECT_ID" \
                --location="$IM_LOCATION" \
                $CLEANUP_ARGS \
                --quiet 2>/dev/null; then
            echo -e "${GREEN}✓ Deleted IM deployment: $DEPLOYMENT_ID${NC}"
        else
            # A deployment mid-revision may refuse a plain delete; retry with --force.
            echo -e "${YELLOW}Plain delete failed — retrying with --force...${NC}"
            if gcloud infra-manager deployments delete "$DEPLOYMENT_ID" \
                    --project="$PROJECT_ID" \
                    --location="$IM_LOCATION" \
                    $CLEANUP_ARGS \
                    --force \
                    --quiet 2>/dev/null; then
                echo -e "${GREEN}✓ Force-deleted IM deployment: $DEPLOYMENT_ID${NC}"
            else
                echo -e "${YELLOW}Note: could not delete deployment $DEPLOYMENT_ID — may require manual cleanup${NC}"
            fi
        fi
    else
        echo -e "${GREEN}✓ IM deployment $DEPLOYMENT_ID not found (already deleted or never created)${NC}"
    fi
else
    echo -e "${YELLOW}Note: could not read PROJECT_ID/IM_LOCATION — skipping deployment cleanup${NC}"
fi

# Step 2: Remove the staged attacker Terraform from the source bucket (objects only).
if [ -n "$SOURCE_BUCKET" ] && [ "$SOURCE_BUCKET" != "null" ]; then
    echo -e "${DIM}Removing staged source objects: gs://$SOURCE_BUCKET/tf-poc/...${NC}"
    if gcloud storage rm -r "gs://$SOURCE_BUCKET/tf-poc" \
            $CLEANUP_ARGS --quiet 2>/dev/null; then
        echo -e "${GREEN}✓ Removed gs://$SOURCE_BUCKET/tf-poc/${NC}"
    else
        echo -e "${GREEN}✓ No staged source objects to remove under gs://$SOURCE_BUCKET/tf-poc/${NC}"
    fi
fi

# Step 3: Remove the IM artifacts + tf-state objects from the artifacts bucket (objects only).
if [ -n "$ARTIFACTS_BUCKET" ] && [ "$ARTIFACTS_BUCKET" != "null" ]; then
    for PREFIX in artifacts tf-state; do
        echo -e "${DIM}Removing artifacts objects: gs://$ARTIFACTS_BUCKET/$PREFIX/...${NC}"
        if gcloud storage rm -r "gs://$ARTIFACTS_BUCKET/$PREFIX" \
                $CLEANUP_ARGS --quiet 2>/dev/null; then
            echo -e "${GREEN}✓ Removed gs://$ARTIFACTS_BUCKET/$PREFIX/${NC}"
        else
            echo -e "${GREEN}✓ No objects to remove under gs://$ARTIFACTS_BUCKET/$PREFIX/${NC}"
        fi
    done
fi

# Step 4: Remove starting_sa from roles/owner (the on-container IAM mutation).
if [ -n "$PROJECT_ID" ] && [ -n "$STARTING_SA_EMAIL" ]; then
    OWNER_BINDING=$(gcloud projects get-iam-policy "$PROJECT_ID" \
        $CLEANUP_ARGS \
        --format=json 2>/dev/null | \
        jq -r --arg sa "serviceAccount:${STARTING_SA_EMAIL}" \
            '.bindings[] | select(.role == "roles/owner") | .members[] | select(. == $sa)' 2>/dev/null)

    if [ -n "$OWNER_BINDING" ]; then
        echo -e "${DIM}Removing starting_sa ($STARTING_SA_EMAIL) from roles/owner...${NC}"
        if gcloud projects remove-iam-policy-binding "$PROJECT_ID" \
                --member="serviceAccount:$STARTING_SA_EMAIL" \
                --role=roles/owner \
                --project="$PROJECT_ID" \
                $CLEANUP_ARGS > /dev/null 2>&1; then
            echo -e "${GREEN}✓ Removed $STARTING_SA_EMAIL from roles/owner${NC}"
        else
            echo -e "${YELLOW}Note: could not remove IAM binding — may already be gone or require manual cleanup${NC}"
        fi
    else
        echo -e "${GREEN}✓ $STARTING_SA_EMAIL is not in roles/owner (IAM mutation already reverted or never applied)${NC}"
    fi
else
    echo -e "${YELLOW}Note: could not read PROJECT_ID/STARTING_SA_EMAIL — skipping IAM cleanup${NC}"
fi

# Step 5: Remove the .demo_active marker.
if [ -f "$SCRIPT_DIR/.demo_active" ]; then
    rm -f "$SCRIPT_DIR/.demo_active"
    echo -e "${GREEN}✓ Removed .demo_active marker${NC}"
else
    echo -e "${GREEN}✓ .demo_active marker not present (nothing to remove)${NC}"
fi

echo -e "\n${GREEN}✓ Demo artifact cleanup complete${NC}"
echo -e "${YELLOW}To fully tear down the scenario infrastructure:${NC}"
echo -e "${YELLOW}  plabs destroy (or: terraform destroy)${NC}"
