#!/bin/bash

# Cross-Account Lambda Function Code Update Attack Cleanup
# This script restores the original Lambda function code and removes malicious changes


# Disable AWS CLI paging
export AWS_PAGER=""

echo "🧹 Starting Cross-Account Lambda Attack Cleanup"
echo "=============================================="

# Source demo permissions library for safety restore
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/../../../../../../../../scripts/lib/demo_permissions.sh"

# Safety: remove any orphaned restriction policies
restore_helpful_permissions "$SCRIPT_DIR/scenario.yaml" 2>/dev/null || true

# Check if AWS CLI is configured
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI is not installed or not in PATH"
    exit 1
fi

# Retrieve scenario credentials from Terraform outputs
cd ../../../../../../..
MODULE_OUTPUT=$(terraform output -json 2>/dev/null | jq -r '.cross_account_dev_to_prod_multi_hop_lambda_invoke_update.value // empty')
ADMIN_ACCESS_KEY=$(terraform output -raw prod_admin_user_for_cleanup_access_key_id 2>/dev/null)
ADMIN_SECRET_KEY=$(terraform output -raw prod_admin_user_for_cleanup_secret_access_key 2>/dev/null)
STARTING_ACCESS_KEY_ID=$(echo "$MODULE_OUTPUT" | jq -r '.starting_user_access_key_id')
STARTING_SECRET_ACCESS_KEY=$(echo "$MODULE_OUTPUT" | jq -r '.starting_user_secret_access_key')
DEV_ROLE_ARN=$(echo "$MODULE_OUTPUT" | jq -r '.dev_lambda_invoke_role_arn')
cd - > /dev/null

if [ -z "$ADMIN_ACCESS_KEY" ] || [ "$ADMIN_ACCESS_KEY" == "null" ]; then
    echo "❌ Could not find admin cleanup credentials in terraform output"
    exit 1
fi
if [ -z "$STARTING_ACCESS_KEY_ID" ] || [ "$STARTING_ACCESS_KEY_ID" == "null" ] || [ -z "$DEV_ROLE_ARN" ]; then
    echo "❌ Could not find starting user credentials or dev role ARN in terraform output"
    exit 1
fi

echo "✅ Retrieved credentials from Terraform outputs"

# Step 1: Assume the dev Lambda invoke role
echo ""
echo "📋 Step 1: Assuming dev Lambda invoke role..."
echo "Assuming role: $DEV_ROLE_ARN"

# Get temporary credentials for the dev role
export AWS_ACCESS_KEY_ID="$STARTING_ACCESS_KEY_ID"
export AWS_SECRET_ACCESS_KEY="$STARTING_SECRET_ACCESS_KEY"
unset AWS_SESSION_TOKEN
TEMP_CREDS=$(aws sts assume-role \
    --role-arn "$DEV_ROLE_ARN" \
    --role-session-name "lambda-cleanup-demo" \
    --output json)

if [ $? -ne 0 ]; then
    echo "❌ Failed to assume dev role"
    exit 1
fi

# Extract credentials
export AWS_ACCESS_KEY_ID=$(echo $TEMP_CREDS | jq -r '.Credentials.AccessKeyId')
export AWS_SECRET_ACCESS_KEY=$(echo $TEMP_CREDS | jq -r '.Credentials.SecretAccessKey')
export AWS_SESSION_TOKEN=$(echo $TEMP_CREDS | jq -r '.Credentials.SessionToken')
export AWS_DEFAULT_REGION="us-west-2"

echo "✅ Successfully assumed dev Lambda invoke role"

# Step 2: Get the prod Lambda function ARN using admin cleanup credentials
# Per Pathfinding Labs convention: cleanup uses the admin-for-cleanup user's
# Terraform output credentials, never CLI profiles.
echo ""
echo "📋 Step 2: Getting prod Lambda function ARN..."
export AWS_ACCESS_KEY_ID="$ADMIN_ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="$ADMIN_SECRET_KEY"
unset AWS_SESSION_TOKEN
PROD_ACCOUNT_ID=$(aws sts get-caller-identity --query 'Account' --output text)
FUNCTION_NAME=$(aws lambda list-functions --query "Functions[?starts_with(FunctionName, 'pl-prod-hello-world-')].FunctionName" --output text | head -1)

if [ -z "$FUNCTION_NAME" ]; then
    echo "❌ Could not find prod Lambda function"
    exit 1
fi

# Construct the full ARN for cross-account access
FUNCTION_ARN="arn:aws:lambda:us-west-2:${PROD_ACCOUNT_ID}:function:${FUNCTION_NAME}"
echo "Found function: $FUNCTION_NAME"
echo "Full ARN: $FUNCTION_ARN"

# Step 3: Restore original hello world code
echo ""
echo "📋 Step 3: Restoring original Lambda function code..."

# Create original hello world code
cat > /tmp/hello_world.py << 'EOF'
def lambda_handler(event, context):
    return {
        'statusCode': 200,
        'body': 'Hello from Pathfinding Labs!'
    }
EOF

# Create zip file
cd /tmp
zip -q restore_lambda.zip hello_world.py

# Update the function code back to original using full ARN
aws lambda update-function-code \
    --function-name "$FUNCTION_ARN" \
    --zip-file "fileb://restore_lambda.zip"

if [ $? -eq 0 ]; then
    echo "✅ Successfully restored original Lambda function code"
else
    echo "❌ Failed to restore Lambda function code"
    exit 1
fi

# Step 4: Verify the function is back to normal
echo ""
echo "📋 Step 4: Verifying function restoration..."

RESPONSE=$(aws lambda invoke \
    --function-name "$FUNCTION_ARN" \
    --payload '{}' \
    /tmp/restore_response.json)

if [ $? -eq 0 ]; then
    echo "✅ Function restored successfully"
    echo "Response: $(cat /tmp/restore_response.json | jq -r '.body')"
else
    echo "❌ Failed to verify function restoration"
    exit 1
fi

# Cleanup
echo ""
echo "🧹 Cleaning up temporary files..."
rm -f /tmp/restore_lambda.py /tmp/restore_lambda.zip /tmp/restore_response.json

echo ""
echo "✅ Cleanup completed successfully!"
echo "The prod Lambda function has been restored to its original state."

# Clear demo active marker for plabs tracking
rm -f "$(dirname "$0")/.demo_active"
