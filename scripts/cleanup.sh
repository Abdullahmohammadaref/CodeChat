#!/usr/bin/env bash
# Deletes everything deploy.sh created. Safe to run more than once.
set -uo pipefail

FUNCTION_NAME="${FUNCTION_NAME:-ai-app}"
export AWS_REGION="${AWS_REGION:-eu-central-1}"
ROLE_NAME="${FUNCTION_NAME}-role"

cd "$(dirname "$0")/.."
aws lambda delete-function-url-config --function-name "$FUNCTION_NAME" 2>/dev/null && echo "Deleted Function URL"
aws lambda delete-function --function-name "$FUNCTION_NAME" >/dev/null 2>&1 && echo "Deleted Lambda function $FUNCTION_NAME"
aws logs delete-log-group --log-group-name "/aws/lambda/$FUNCTION_NAME" 2>/dev/null && echo "Deleted log group"
aws iam delete-role-policy --role-name "$ROLE_NAME" --policy-name bedrock-invoke 2>/dev/null
aws iam detach-role-policy --role-name "$ROLE_NAME" \
  --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole 2>/dev/null
aws iam delete-role --role-name "$ROLE_NAME" 2>/dev/null && echo "Deleted IAM role $ROLE_NAME"
rm -f .function-url
echo "Clean-up finished."
