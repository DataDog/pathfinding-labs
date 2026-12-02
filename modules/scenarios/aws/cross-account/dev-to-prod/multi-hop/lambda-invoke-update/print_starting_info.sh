#!/bin/bash

# Script to print starting information for Pathrunner exploitation tool
# This extracts credentials and target information needed to run the attack

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Pathrunner Starting Information${NC}"
echo -e "${GREEN}========================================${NC}\n"

# Retrieve scenario credentials from Terraform outputs
cd ../../../../../../..
MODULE_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.cross_account_dev_to_prod_multi_hop_lambda_invoke_update.value // empty')
cd - > /dev/null

if [ -z "$MODULE_OUTPUT" ]; then
    echo -e "${RED}Error: Could not find scenario outputs in terraform output${NC}"
    echo "Is the scenario deployed? (plabs apply with this scenario enabled)"
    exit 1
fi

STARTING_ACCESS_KEY_ID=$(echo "$MODULE_OUTPUT" | jq -r '.starting_user_access_key_id')
STARTING_SECRET_ACCESS_KEY=$(echo "$MODULE_OUTPUT" | jq -r '.starting_user_secret_access_key')
STARTING_USER_ARN=$(echo "$MODULE_OUTPUT" | jq -r '.starting_user_arn')
DEV_ROLE_ARN=$(echo "$MODULE_OUTPUT" | jq -r '.dev_lambda_invoke_role_arn')
PROD_LAMBDA_ARN=$(echo "$MODULE_OUTPUT" | jq -r '.prod_lambda_function_arn')

echo -e "${YELLOW}Starting Credentials (dev account):${NC}"
echo "STARTING_USER_ARN=$STARTING_USER_ARN"
echo "AWS_ACCESS_KEY_ID=$STARTING_ACCESS_KEY_ID"
echo "AWS_SECRET_ACCESS_KEY=$STARTING_SECRET_ACCESS_KEY"
echo ""

echo -e "${YELLOW}Target Information:${NC}"
echo "DEV_ROLE_ARN=$DEV_ROLE_ARN"
echo "PROD_LAMBDA_FUNCTION_ARN=$PROD_LAMBDA_ARN"
echo ""

echo -e "${YELLOW}Existing Resources to Exploit:${NC}"
echo "EXISTING_PROD_LAMBDA_FUNCTION_NAME=pl-prod-hello-world-*"
echo "EXISTING_PROD_LAMBDA_FUNCTION_ARN=$PROD_LAMBDA_ARN"
echo ""

echo -e "${BLUE}Attack Path:${NC}"
echo "Cross-account dev → prod: Lambda function code update to extract credentials"
echo "Dev role updates prod Lambda → Invokes Lambda → Extracts prod credentials"
