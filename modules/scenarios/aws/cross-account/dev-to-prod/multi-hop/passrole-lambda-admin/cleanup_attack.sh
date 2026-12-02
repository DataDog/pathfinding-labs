#!/bin/bash

# Cross-Account PassRole to Lambda Admin Attack Cleanup
# This script removes any Lambda functions created during the multi-hop attack demo
# Path: pl-pathfinding-starting-user-dev -> pl-lambda-prod-updater -> pl-lambda-updater -> pl-Lambda-admin


# Disable AWS CLI paging
export AWS_PAGER=""

echo "🧹 Starting Cross-Account PassRole to Lambda Admin Attack Cleanup"
echo "================================================================="

# Source demo permissions library for safety restore
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/../../../../../../../../scripts/lib/demo_permissions.sh"

# Safety: remove any orphaned restriction policies
restore_helpful_permissions "$SCRIPT_DIR/scenario.yaml" 2>/dev/null || true

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "❌ AWS CLI is not installed or not in PATH"
    exit 1
fi

# Per Pathfinding Labs convention: cleanup uses the admin-for-cleanup user's
# Terraform output credentials, never CLI profiles.
cd ../../../../../../..
ADMIN_ACCESS_KEY=$(terraform output -raw prod_admin_user_for_cleanup_access_key_id 2>/dev/null)
ADMIN_SECRET_KEY=$(terraform output -raw prod_admin_user_for_cleanup_secret_access_key 2>/dev/null)
cd - > /dev/null

if [ -z "$ADMIN_ACCESS_KEY" ] || [ "$ADMIN_ACCESS_KEY" == "null" ]; then
    echo "❌ Could not find admin cleanup credentials in terraform output"
    exit 1
fi

export AWS_ACCESS_KEY_ID="$ADMIN_ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="$ADMIN_SECRET_KEY"
unset AWS_SESSION_TOKEN

echo "✅ Retrieved admin cleanup credentials from Terraform outputs"

# Step 1: Check for and remove demo Lambda functions using admin cleanup profile
echo ""
echo "📋 Step 1: Checking for Lambda functions with 'pl-privesc-demo-' prefix..."
echo "Using admin cleanup profile to list and delete Lambda functions in prod account..."

# List Lambda functions that might have been created during the demo using admin profile
if LAMBDA_FUNCTIONS=$(aws lambda list-functions --output json 2>/dev/null); then
    DEMO_FUNCTIONS=$(echo "$LAMBDA_FUNCTIONS" | jq -r '.Functions[] | select(.FunctionName | startswith("pl-privesc-demo-")) | .FunctionName')
    
    if [ -n "$DEMO_FUNCTIONS" ]; then
        FUNCTION_COUNT=$(echo "$DEMO_FUNCTIONS" | wc -l)
        echo "Found $FUNCTION_COUNT Lambda function(s) with 'pl-privesc-demo-' prefix:"
        echo "$DEMO_FUNCTIONS" | while read -r function_name; do
            echo "  - $function_name"
        done
        echo ""
        
        echo "📋 Step 2: Removing Lambda functions..."
        
        # Delete each Lambda function using admin profile
        echo "$DEMO_FUNCTIONS" | while read -r function_name; do
            echo "Deleting Lambda function: $function_name"
            if aws lambda delete-function --function-name "$function_name" 2>/dev/null; then
                echo "✅ Successfully deleted Lambda function: $function_name"
            else
                echo "❌ Failed to delete Lambda function: $function_name"
            fi
        done
        
        echo ""
        echo "📋 Step 3: Verifying cleanup..."
        
        # Verify that all Lambda functions have been removed using admin profile
        if REMAINING_FUNCTIONS=$(aws lambda list-functions --output json 2>/dev/null); then
            REMAINING_DEMO_FUNCTIONS=$(echo "$REMAINING_FUNCTIONS" | jq -r '.Functions[] | select(.FunctionName | startswith("pl-privesc-demo-")) | .FunctionName')
            if [ -z "$REMAINING_DEMO_FUNCTIONS" ]; then
                echo "✅ All demo Lambda functions successfully removed"
            else
                echo "⚠️ Warning: Some demo Lambda functions still remain"
                echo "Remaining functions:"
                echo "$REMAINING_DEMO_FUNCTIONS" | while read -r function_name; do
                    echo "  - $function_name"
                done
            fi
        else
            echo "⚠️ Warning: Could not verify cleanup (insufficient permissions)"
        fi
        
    else
        echo "✅ No demo Lambda functions found"
    fi
    
else
    echo "⚠️ Warning: Could not list Lambda functions"
    echo "This could be because:"
    echo "1. The pl-admin-cleanup-prod profile is not configured"
    echo "2. Lambda service is not available in this region"
    echo "3. No Lambda functions exist"
fi

echo ""
echo "✅ Cleanup completed successfully!"
echo "Any Lambda functions created during the attack demo have been removed."

# Clear demo active marker for plabs tracking
rm -f "$(dirname "$0")/.demo_active"
