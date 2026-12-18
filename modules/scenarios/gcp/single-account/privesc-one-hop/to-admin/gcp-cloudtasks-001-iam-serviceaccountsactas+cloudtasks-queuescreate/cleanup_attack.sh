#!/bin/bash

# Cleanup script for gcp-cloudtasks-001-iam-serviceaccountsactas+cloudtasks-queuescreate
#
# Cleans up:
#   1. The attack Cloud Tasks queue created by demo_attack.sh (deleting the queue
#      drains and removes any tasks still on it)
#   2. The roles/owner IAM binding added for starting_sa (the IAM mutation the task performed)
#   3. The .demo_active marker
#
# To tear down the entire scenario (SAs, roles, secret), run:
#   plabs destroy   (or: terraform destroy)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
DIM='\033[2m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${YELLOW}Cleaning up gcp-cloudtasks-001 demo artifacts${NC}"

cd "$SCRIPT_DIR/../../../../../../../gcp"

MODULE_OUTPUT=$(terraform output -json 2>/dev/null | \
    jq -r '.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_001_iam_serviceaccountsactas_cloudtasks_queuescreate.value // empty')

PROJECT_ID=$(terraform output -raw gcp_project_id 2>/dev/null)
[ -z "$PROJECT_ID" ] && PROJECT_ID=$(echo "$MODULE_OUTPUT" | jq -r '.project_id // empty')
STARTING_SA_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.starting_sa_email // empty')
REGION=$(echo "$MODULE_OUTPUT" | jq -r '.region // empty')
DEPLOYER_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.deployer_email // empty')
RESOURCE_SUFFIX=$(terraform output -raw resource_suffix 2>/dev/null)

ENV_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.gcp_prod_environment.value // empty')
ADMIN_CLEANUP_SA=$(echo "$ENV_OUTPUT" | jq -r '.admin_cleanup_service_account_email // empty')

cd - > /dev/null

QUEUE_NAME="pl-ct001-attack-queue-${RESOURCE_SUFFIX:-demo}"

# Pick cleanup identity: prefer admin cleanup SA, fall back to deployer ADC
if [ -n "$ADMIN_CLEANUP_SA" ] && [ "$ADMIN_CLEANUP_SA" != "null" ]; then
    CLEANUP_ARGS="--impersonate-service-account=$ADMIN_CLEANUP_SA"
else
    CLEANUP_ARGS=""
fi

# Step 1: Delete the attack Cloud Tasks queue (deleting it drains its tasks too)
if [ -n "$PROJECT_ID" ] && [ -n "$REGION" ]; then
    QUEUE_EXISTS=$(gcloud tasks queues describe "$QUEUE_NAME" \
        --location="$REGION" \
        --project="$PROJECT_ID" \
        $CLEANUP_ARGS \
        --format="value(name)" 2>/dev/null)
    if [ -n "$QUEUE_EXISTS" ]; then
        echo -e "${DIM}Deleting attack Cloud Tasks queue: $QUEUE_NAME (drains its tasks)...${NC}"
        if gcloud tasks queues delete "$QUEUE_NAME" \
                --location="$REGION" \
                --project="$PROJECT_ID" \
                $CLEANUP_ARGS \
                --quiet 2>/dev/null; then
            echo -e "${GREEN}✓ Deleted Cloud Tasks queue: $QUEUE_NAME${NC}"
        else
            echo -e "${YELLOW}Note: could not delete queue $QUEUE_NAME — may require manual cleanup${NC}"
        fi
    else
        echo -e "${GREEN}✓ Attack queue $QUEUE_NAME not found (already deleted or never created)${NC}"
    fi
else
    echo -e "${YELLOW}Note: could not read PROJECT_ID/REGION — skipping queue cleanup${NC}"
fi

# Step 2: Remove starting_sa from roles/owner (the IAM mutation the task performed)
if [ -n "$PROJECT_ID" ] && [ -n "$STARTING_SA_EMAIL" ]; then
    OWNER_BINDING=$(gcloud projects get-iam-policy "$PROJECT_ID" \
        $CLEANUP_ARGS \
        --format=json 2>/dev/null | \
        jq -r --arg sa "serviceAccount:${STARTING_SA_EMAIL}" \
            '.bindings[] | select(.role == "roles/owner") | .members[] | select(. == $sa)' 2>/dev/null)

    if [ -n "$OWNER_BINDING" ]; then
        echo -e "${DIM}Removing starting_sa ($STARTING_SA_EMAIL) from roles/owner...${NC}"
        REMOVE_CMD="gcloud projects remove-iam-policy-binding $PROJECT_ID --member=serviceAccount:$STARTING_SA_EMAIL --role=roles/owner --project=$PROJECT_ID $CLEANUP_ARGS"
        if eval "$REMOVE_CMD" > /dev/null 2>&1; then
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

# Step 3: Remove the .demo_active marker
if [ -f "$SCRIPT_DIR/.demo_active" ]; then
    rm -f "$SCRIPT_DIR/.demo_active"
    echo -e "${GREEN}✓ Removed .demo_active marker${NC}"
else
    echo -e "${GREEN}✓ .demo_active marker not present (nothing to remove)${NC}"
fi

echo -e "\n${GREEN}✓ Demo artifact cleanup complete${NC}"
echo -e "${YELLOW}To fully tear down the scenario infrastructure:${NC}"
echo -e "${YELLOW}  plabs destroy (or: terraform destroy)${NC}"
