#!/bin/bash

# Cleanup script for gcp-cloudtasks-002-iam-serviceaccountsactas+cloudtasks-taskscreate
#
# Cleans up:
#   1. The attack task on the EXISTING queue, if still present (tasks normally
#      auto-drain off the queue once dispatched, so there is usually nothing to do)
#   2. The roles/owner IAM binding added for starting_sa (the IAM mutation from the attack)
#   3. The .demo_active marker
#
# NOTE: unlike gcp-cloudtasks-001, the Cloud Tasks queue is Terraform-managed and
# is NOT deleted here — removing it would fight Terraform state. Only the attack
# artifacts are reverted.
#
# To tear down the entire scenario (SAs, roles, queue, secret), run:
#   plabs destroy   (or: terraform destroy)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
DIM='\033[2m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${YELLOW}Cleaning up gcp-cloudtasks-002 demo artifacts${NC}"

cd "$SCRIPT_DIR/../../../../../../../gcp"

MODULE_OUTPUT=$(terraform output -json 2>/dev/null | \
    jq -r '.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudtasks_002_iam_serviceaccountsactas_cloudtasks_taskscreate.value // empty')

PROJECT_ID=$(terraform output -raw gcp_project_id 2>/dev/null)
[ -z "$PROJECT_ID" ] && PROJECT_ID=$(echo "$MODULE_OUTPUT" | jq -r '.project_id // empty')
STARTING_SA_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.starting_sa_email // empty')
REGION=$(echo "$MODULE_OUTPUT" | jq -r '.region // empty')
QUEUE_NAME=$(echo "$MODULE_OUTPUT" | jq -r '.queue_name // empty')
[ -z "$QUEUE_NAME" ] || [ "$QUEUE_NAME" = "null" ] && QUEUE_NAME="pl-prod-ct002-queue"
DEPLOYER_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.deployer_email // empty')
RESOURCE_SUFFIX=$(terraform output -raw resource_suffix 2>/dev/null)

ENV_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.gcp_prod_environment.value // empty')
ADMIN_CLEANUP_SA=$(echo "$ENV_OUTPUT" | jq -r '.admin_cleanup_service_account_email // empty')

cd - > /dev/null

TASK_NAME="pl-ct002-attack-task-${RESOURCE_SUFFIX:-demo}"

# Pick cleanup identity: prefer admin SA, fall back to deployer
if [ -n "$ADMIN_CLEANUP_SA" ]; then
    CLEANUP_ARGS="--impersonate-service-account=$ADMIN_CLEANUP_SA"
else
    CLEANUP_ARGS=""
fi

# Step 1: Delete the attack task if it is still on the queue.
# Cloud Tasks removes tasks from the queue once they dispatch successfully, so in
# the common case there is nothing left to delete — that is expected, not an error.
# The queue itself is Terraform-managed and intentionally left in place.
if [ -n "$PROJECT_ID" ] && [ -n "$REGION" ]; then
    TASK_EXISTS=$(gcloud tasks describe "$TASK_NAME" \
        --queue="$QUEUE_NAME" \
        --location="$REGION" \
        --project="$PROJECT_ID" \
        $CLEANUP_ARGS \
        --format="value(name)" 2>/dev/null)
    if [ -n "$TASK_EXISTS" ]; then
        echo -e "${DIM}Deleting attack task $TASK_NAME from queue $QUEUE_NAME...${NC}"
        if gcloud tasks delete "$TASK_NAME" \
                --queue="$QUEUE_NAME" \
                --location="$REGION" \
                --project="$PROJECT_ID" \
                $CLEANUP_ARGS \
                --quiet 2>/dev/null; then
            echo -e "${GREEN}✓ Deleted attack task: $TASK_NAME${NC}"
        else
            echo -e "${YELLOW}Note: could not delete task $TASK_NAME — may require manual cleanup${NC}"
        fi
    else
        echo -e "${GREEN}✓ Attack task not present (already dispatched and auto-drained, as expected)${NC}"
    fi
    echo -e "${DIM}Leaving the Terraform-managed queue $QUEUE_NAME in place.${NC}"
else
    echo -e "${YELLOW}Note: could not read PROJECT_ID/REGION — skipping task cleanup${NC}"
fi

# Step 2: Remove starting_sa from roles/owner (the IAM mutation the attack performed)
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
