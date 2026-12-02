#!/bin/bash
# Prints starting information for exploitation tooling: credentials and
# targets come from Terraform outputs (no CLI profiles).

set -e
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Pathrunner Starting Information${NC}"
echo -e "${GREEN}========================================${NC}\n"

cd ../../../../../../..
MODULE_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.cross_account_dev_to_prod_multi_hop_multi_hop_both_sides.value // empty')
cd - > /dev/null

if [ -z "$MODULE_OUTPUT" ]; then
    echo -e "${RED}Error: Could not find scenario outputs in terraform output${NC}"
    echo "Is the scenario deployed? (plabs apply with this scenario enabled)"
    exit 1
fi

echo -e "${YELLOW}Starting Credentials (dev account):${NC}"
echo "STARTING_USER_ARN=$(echo "$MODULE_OUTPUT" | jq -r '.starting_user_arn')"
echo "AWS_ACCESS_KEY_ID=$(echo "$MODULE_OUTPUT" | jq -r '.starting_user_access_key_id')"
echo "AWS_SECRET_ACCESS_KEY=$(echo "$MODULE_OUTPUT" | jq -r '.starting_user_secret_access_key')"
echo ""
echo -e "${YELLOW}Target Information:${NC}"
echo "HELPDESK_ROLE_ARN=$(echo "$MODULE_OUTPUT" | jq -r '.helpdesk_role_arn')"
echo "TRUSTSDEV_ROLE_ARN=$(echo "$MODULE_OUTPUT" | jq -r '.trustsdev_role_arn')"
echo "JEREMY_USER_ARN=$(echo "$MODULE_OUTPUT" | jq -r '.jeremy_user_arn')"
echo "FLAG_PARAMETER=$(echo "$MODULE_OUTPUT" | jq -r '.flag_ssm_parameter_name')"
