#!/bin/bash

# Cleanup script for SageMaker UpdateNotebookInstanceLifecycleConfig privilege escalation demo
# This script restores the lifecycle config to its benign placeholder content and removes
# S3 proof objects. It does NOT delete the lifecycle config — that is Terraform-managed.

# Disable AWS CLI paging
export AWS_PAGER=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Source demo permissions library for safety restore
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/../../../../../../../scripts/lib/demo_permissions.sh"

# Safety: remove any orphaned restriction policies
restore_helpful_permissions "$SCRIPT_DIR/scenario.yaml" 2>/dev/null || true

# Configuration
STARTING_USER="pl-prod-sagemaker-006-to-admin-starting-user"

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Cleanup: SageMaker UpdateNotebookInstanceLifecycleConfig${NC}"
echo -e "${GREEN}========================================${NC}\n"

# Step 1: Get admin credentials and region from Terraform
echo -e "${YELLOW}Step 1: Getting admin cleanup credentials from Terraform${NC}"
cd ../../../../../../..  # Navigate to root of terraform project

# Get admin cleanup user credentials from root terraform output
ADMIN_ACCESS_KEY=$(terraform output -raw prod_admin_user_for_cleanup_access_key_id 2>/dev/null)
ADMIN_SECRET_KEY=$(terraform output -raw prod_admin_user_for_cleanup_secret_access_key 2>/dev/null)
CURRENT_REGION=$(terraform output -raw aws_region 2>/dev/null || echo "")

if [ -z "$ADMIN_ACCESS_KEY" ] || [ "$ADMIN_ACCESS_KEY" == "null" ]; then
    echo -e "${RED}Error: Could not find admin cleanup credentials in terraform output${NC}"
    echo "Make sure the admin cleanup user is deployed"
    exit 1
fi

if [ -z "$CURRENT_REGION" ]; then
    echo -e "${YELLOW}Warning: Could not retrieve region from Terraform, defaulting to us-east-1${NC}"
    CURRENT_REGION="us-east-1"
fi

# Get scenario details from grouped output
MODULE_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.single_account_privesc_one_hop_to_admin_sagemaker_006_sagemaker_updatenotebookinstancelifecycleconfig.value // empty')

if [ -z "$MODULE_OUTPUT" ]; then
    echo -e "${RED}Error: Could not find terraform output for scenario${NC}"
    echo "The scenario may not be deployed"
    exit 1
fi

NOTEBOOK_NAME=$(echo "$MODULE_OUTPUT" | jq -r '.notebook_instance_name')
LC_CONFIG_NAME=$(echo "$MODULE_OUTPUT" | jq -r '.lifecycle_config_name')
PROOF_BUCKET=$(echo "$MODULE_OUTPUT" | jq -r '.proof_bucket_name')

# Set admin credentials
export AWS_ACCESS_KEY_ID="$ADMIN_ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="$ADMIN_SECRET_KEY"
export AWS_REGION="$CURRENT_REGION"
export AWS_DEFAULT_REGION="$CURRENT_REGION"
unset AWS_SESSION_TOKEN

echo "Region from Terraform: $CURRENT_REGION"
echo -e "${GREEN}✓ Retrieved admin credentials${NC}\n"

# Navigate back to scenario directory
cd - > /dev/null

# Get account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query 'Account' --output text)
echo "Account ID: $ACCOUNT_ID"
echo "Notebook: $NOTEBOOK_NAME"
echo "Lifecycle config: $LC_CONFIG_NAME"
echo "Proof bucket: $PROOF_BUCKET"
echo ""

# Step 2: Restore lifecycle config to benign placeholder
# Lesson #10: Do NOT delete the lifecycle config — it is Terraform-managed.
# Lesson #1: Config update succeeds regardless of notebook state; no need to stop first.
echo -e "${YELLOW}Step 2: Restoring lifecycle config to benign placeholder${NC}"
echo "Restoring OnStart content on: $LC_CONFIG_NAME"

BENIGN_SCRIPT='#!/bin/bash
echo "placeholder lifecycle script"
exit 0'
BENIGN_B64=$(echo "$BENIGN_SCRIPT" | base64 | tr -d '\n')

if aws sagemaker describe-notebook-instance-lifecycle-config \
    --notebook-instance-lifecycle-config-name "$LC_CONFIG_NAME" \
    --region "$CURRENT_REGION" &> /dev/null; then

    aws sagemaker update-notebook-instance-lifecycle-config \
        --notebook-instance-lifecycle-config-name "$LC_CONFIG_NAME" \
        --on-start Content="$BENIGN_B64" \
        --region "$CURRENT_REGION"

    echo -e "${GREEN}✓ Restored lifecycle config to benign placeholder${NC}"
else
    echo -e "${YELLOW}Lifecycle config $LC_CONFIG_NAME not found (may have been deleted)${NC}"
fi
echo ""

# Step 3: Clean up S3 proof and debug objects
echo -e "${YELLOW}Step 3: Cleaning up S3 proof objects${NC}"

if [ -n "$PROOF_BUCKET" ] && [ "$PROOF_BUCKET" != "null" ]; then
    echo "Cleaning runtime artifacts from s3://$PROOF_BUCKET/results/"

    OBJECTS=$(aws s3 ls "s3://$PROOF_BUCKET/results/" --region "$CURRENT_REGION" --recursive 2>/dev/null)
    if [ -n "$OBJECTS" ]; then
        aws s3 rm "s3://$PROOF_BUCKET/results/" \
            --region "$CURRENT_REGION" \
            --recursive
        echo -e "${GREEN}✓ Removed proof objects from S3${NC}"
    else
        echo -e "${YELLOW}No proof objects found (may already be cleaned)${NC}"
    fi
else
    echo -e "${YELLOW}Proof bucket name not available, skipping S3 cleanup${NC}"
fi
echo ""

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}CLEANUP COMPLETE${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "\n${YELLOW}Summary:${NC}"
echo "- Restored lifecycle config to benign placeholder: $LC_CONFIG_NAME"
echo "- Cleaned up S3 proof objects from: $PROOF_BUCKET"
echo -e "\n${GREEN}The environment has been restored to its original state.${NC}"
echo -e "${YELLOW}The infrastructure (users, roles, notebook, lifecycle config) remains deployed${NC}"
echo -e "${YELLOW}To remove all infrastructure, set the scenario flag to false and run terraform apply${NC}\n"

# Clear demo active marker for plabs tracking
rm -f "$(dirname "$0")/.demo_active"
