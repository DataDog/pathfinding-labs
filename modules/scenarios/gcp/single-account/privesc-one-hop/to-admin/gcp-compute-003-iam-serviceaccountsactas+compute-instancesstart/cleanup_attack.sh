#!/bin/bash

# Cleanup script for gcp-compute-003-iam-serviceaccountsactas+compute-instancesstart
#
# IMPORTANT: The target VM (pl-cmp003-target-vm) is TERRAFORM-MANAGED. Unlike
# gcp-compute-001 (which creates its own VM), this scenario injects into and
# starts a pre-existing, Terraform-owned VM. We must NOT delete it — terraform
# destroy owns its lifecycle. Instead we restore it to its original state so the
# lab is re-runnable.
#
# Cleans up:
#   1. The injected startup-script metadata key on the Terraform-managed VM
#   2. Stops the VM again (restore the TERMINATED starting state)
#   3. The roles/owner IAM binding added for starting_sa (the on-VM IAM mutation)
#   4. The .demo_active marker
#
# Cleanup runs as the admin cleanup SA (from the gcp_prod_environment output),
# impersonated per-command. This is the only line of defense for the out-of-band
# IAM binding and metadata mutation: GCP has no force_destroy equivalent.
#
# To tear down the entire scenario (SAs, roles, VM, secret), run:
#   plabs destroy   (or: terraform destroy)

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'
DIM='\033[2m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo -e "${YELLOW}Cleaning up gcp-compute-003 demo artifacts${NC}"

cd "$SCRIPT_DIR/../../../../../../../gcp"

MODULE_OUTPUT=$(terraform output -json 2>/dev/null | \
    jq -r '.gcp_single_account_privesc_one_hop_to_admin_gcp_compute_003_iam_serviceaccountsactas_compute_instancesstart.value // empty')

PROJECT_ID=$(terraform output -raw gcp_project_id 2>/dev/null)
[ -z "$PROJECT_ID" ] && PROJECT_ID=$(echo "$MODULE_OUTPUT" | jq -r '.project_id // empty')
STARTING_SA_EMAIL=$(echo "$MODULE_OUTPUT" | jq -r '.starting_sa_email // empty')
REGION=$(echo "$MODULE_OUTPUT" | jq -r '.region // empty')
ZONE=$(echo "$MODULE_OUTPUT" | jq -r '.zone // empty')
[ -z "$ZONE" ] || [ "$ZONE" = "null" ] && ZONE="${REGION}-a"
VM_NAME=$(echo "$MODULE_OUTPUT" | jq -r '.target_vm_name // empty')
[ -z "$VM_NAME" ] || [ "$VM_NAME" = "null" ] && VM_NAME="pl-cmp003-target-vm"

ENV_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.gcp_prod_environment.value // empty')
ADMIN_CLEANUP_SA=$(echo "$ENV_OUTPUT" | jq -r '.admin_cleanup_service_account_email // empty')

cd - > /dev/null

# Pick cleanup identity: prefer admin SA, fall back to deployer ADC.
if [ -n "$ADMIN_CLEANUP_SA" ] && [ "$ADMIN_CLEANUP_SA" != "null" ]; then
    CLEANUP_ARGS="--impersonate-service-account=$ADMIN_CLEANUP_SA"
else
    CLEANUP_ARGS=""
fi

# Step 1: Remove the injected startup-script metadata key from the Terraform-managed VM.
if [ -n "$PROJECT_ID" ] && [ -n "$ZONE" ]; then
    VM_EXISTS=$(gcloud compute instances describe "$VM_NAME" \
        --zone="$ZONE" \
        --project="$PROJECT_ID" \
        $CLEANUP_ARGS \
        --format="value(name)" 2>/dev/null)
    if [ -n "$VM_EXISTS" ]; then
        echo -e "${DIM}Removing injected startup-script metadata from $VM_NAME...${NC}"
        if gcloud compute instances remove-metadata "$VM_NAME" \
                --zone="$ZONE" \
                --project="$PROJECT_ID" \
                --keys=startup-script \
                $CLEANUP_ARGS \
                --quiet 2>/dev/null; then
            echo -e "${GREEN}✓ Removed startup-script metadata key from $VM_NAME${NC}"
        else
            echo -e "${YELLOW}Note: could not remove startup-script metadata (may already be gone)${NC}"
        fi

        # Step 2: Stop the VM again to restore the TERMINATED starting state (re-runnable lab).
        VM_STATUS=$(gcloud compute instances describe "$VM_NAME" \
            --zone="$ZONE" \
            --project="$PROJECT_ID" \
            $CLEANUP_ARGS \
            --format="value(status)" 2>/dev/null)
        if [ "$VM_STATUS" = "TERMINATED" ]; then
            echo -e "${GREEN}✓ VM $VM_NAME already TERMINATED (starting state restored)${NC}"
        else
            echo -e "${DIM}Stopping $VM_NAME to restore TERMINATED starting state...${NC}"
            if gcloud compute instances stop "$VM_NAME" \
                    --zone="$ZONE" \
                    --project="$PROJECT_ID" \
                    $CLEANUP_ARGS \
                    --quiet 2>/dev/null; then
                echo -e "${GREEN}✓ Stopped $VM_NAME (TERMINATED starting state restored)${NC}"
            else
                echo -e "${YELLOW}Note: could not stop $VM_NAME — may require manual cleanup${NC}"
            fi
        fi
    else
        echo -e "${YELLOW}Note: Terraform-managed VM $VM_NAME not found — skipping metadata/stop cleanup${NC}"
    fi
else
    echo -e "${YELLOW}Note: could not read PROJECT_ID/ZONE — skipping VM metadata/stop cleanup${NC}"
fi

# Step 3: Remove starting_sa from roles/owner (the IAM mutation the attack performed).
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

# Step 4: Remove the .demo_active marker.
if [ -f "$SCRIPT_DIR/.demo_active" ]; then
    rm -f "$SCRIPT_DIR/.demo_active"
    echo -e "${GREEN}✓ Removed .demo_active marker${NC}"
else
    echo -e "${GREEN}✓ .demo_active marker not present (nothing to remove)${NC}"
fi

echo -e "\n${GREEN}✓ Demo artifact cleanup complete${NC}"
echo -e "${YELLOW}The Terraform-managed VM $VM_NAME was restored (metadata removed, stopped),${NC}"
echo -e "${YELLOW}NOT deleted — terraform owns its lifecycle.${NC}"
echo -e "${YELLOW}To fully tear down the scenario infrastructure:${NC}"
echo -e "${YELLOW}  plabs destroy (or: terraform destroy)${NC}"
