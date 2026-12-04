#!/bin/bash

# Cleanup script for gcp-cloudscheduler-002-iam-serviceaccountsactas+cloudscheduler-jobsupdate
#
# Cleans up:
#   1. The roles/owner IAM binding added for starting_sa (the IAM mutation from the attack)
#   2. The victim job's httpTarget — reverted via terraform apply (Terraform manages it)
#   3. The .demo_active marker
#
# To tear down the entire scenario (SAs, roles, secret, victim job), run:
#   plabs destroy   (or: terraform destroy)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
DIM='\033[2m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${YELLOW}Cleaning up gcp-cloudscheduler-002 demo artifacts${NC}"

cd "$SCRIPT_DIR/../../../../../../../gcp"

MODULE_OUTPUT=$(terraform output -json 2>/dev/null | \
    jq -r '.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002_iam_serviceaccountsactas_cloudscheduler_jobsupdate.value // empty')

PROJECT_ID=$(terraform output -raw gcp_project_id 2>/dev/null)
[ -z "$PROJECT_ID" ] && PROJECT_ID=$(echo "$MODULE_OUTPUT" | jq -r '.project_id // empty')
STARTING_SA_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.starting_sa_email // empty')
VICTIM_JOB_NAME=$(echo "$MODULE_OUTPUT" | jq -r '.victim_job_name // empty')
REGION=$(echo "$MODULE_OUTPUT" | jq -r '.region // empty')
DEPLOYER_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.deployer_email // empty')

ENV_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.gcp_prod_environment.value // empty')
ADMIN_CLEANUP_SA=$(echo "$ENV_OUTPUT" | jq -r '.admin_cleanup_service_account_email // empty')

TF_DIR=$(pwd)
cd - > /dev/null

if [ -n "$ADMIN_CLEANUP_SA" ]; then
    CLEANUP_ARGS="--impersonate-service-account=$ADMIN_CLEANUP_SA"
else
    CLEANUP_ARGS=""
fi

# Step 1: Remove starting_sa from roles/owner
if [ -n "$PROJECT_ID" ] && [ -n "$STARTING_SA_EMAIL" ]; then
    OWNER_BINDING=$(gcloud projects get-iam-policy "$PROJECT_ID" \
        $CLEANUP_ARGS --format=json 2>/dev/null | \
        jq -r --arg sa "serviceAccount:${STARTING_SA_EMAIL}" \
            '.bindings[] | select(.role == "roles/owner") | .members[] | select(. == $sa)' 2>/dev/null)

    if [ -n "$OWNER_BINDING" ]; then
        echo -e "${DIM}Removing $STARTING_SA_EMAIL from roles/owner...${NC}"
        REMOVE_CMD="gcloud projects remove-iam-policy-binding $PROJECT_ID --member=serviceAccount:$STARTING_SA_EMAIL --role=roles/owner --project=$PROJECT_ID $CLEANUP_ARGS"
        if eval "$REMOVE_CMD" > /dev/null 2>&1; then
            echo -e "${GREEN}✓ Removed $STARTING_SA_EMAIL from roles/owner${NC}"
        else
            echo -e "${YELLOW}Note: could not remove IAM binding — may already be gone${NC}"
        fi
    else
        echo -e "${GREEN}✓ $STARTING_SA_EMAIL is not in roles/owner (already clean)${NC}"
    fi
else
    echo -e "${YELLOW}Note: could not read PROJECT_ID/STARTING_SA_EMAIL — skipping IAM cleanup${NC}"
fi

# Step 2: Revert the victim job's httpTarget via terraform apply
# Terraform manages the victim job, so a targeted apply restores it.
if [ -n "$VICTIM_JOB_NAME" ] && [ -n "$PROJECT_ID" ] && [ -n "$REGION" ]; then
    echo -e "${DIM}Reverting victim Cloud Scheduler job via terraform apply...${NC}"
    cd "$TF_DIR"
    # Find the resource address for the victim job in the terraform state
    JOB_RESOURCE=$(terraform state list 2>/dev/null | \
        grep -E "module\.gcp_single_account_privesc_one_hop_to_admin_gcp_cloudscheduler_002.*victim_job" | head -1)
    if [ -n "$JOB_RESOURCE" ]; then
        if terraform apply -target="$JOB_RESOURCE" -auto-approve > /dev/null 2>&1; then
            echo -e "${GREEN}✓ Reverted victim job $VICTIM_JOB_NAME to its original Terraform-managed state${NC}"
        else
            echo -e "${YELLOW}Note: terraform apply for victim job returned non-zero — verify the job manually${NC}"
            echo "  gcloud scheduler jobs describe $VICTIM_JOB_NAME --location=$REGION --project=$PROJECT_ID"
        fi
    else
        echo -e "${YELLOW}Note: could not find victim job resource in terraform state — run 'plabs apply' to restore${NC}"
    fi
    cd - > /dev/null
else
    echo -e "${YELLOW}Note: could not read victim job details — run 'plabs apply' to restore the victim job${NC}"
fi

# Step 3: Remove .demo_active and .original_job_json markers
for marker in ".demo_active" ".original_job_json"; do
    if [ -f "$SCRIPT_DIR/$marker" ]; then
        rm -f "$SCRIPT_DIR/$marker"
        echo -e "${GREEN}✓ Removed $marker${NC}"
    fi
done

echo -e "\n${GREEN}✓ Demo artifact cleanup complete${NC}"
echo -e "${YELLOW}To fully tear down the scenario infrastructure:${NC}"
echo -e "${YELLOW}  plabs destroy (or: terraform destroy)${NC}"
