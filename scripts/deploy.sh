#!/usr/bin/env bash
# Deploys the whole app with the AWS CLI (the console steps in steps/ do the same by hand).
# Usage:  ./scripts/deploy.sh                      # Chef Kai
#         ./scripts/deploy.sh prompts/quiz-master.txt   # any system prompt file
# Optional: FUNCTION_NAME=my-app AWS_REGION=eu-central-1 ./scripts/deploy.sh
set -euo pipefail

FUNCTION_NAME="${FUNCTION_NAME:-ai-app}"
export AWS_REGION="${AWS_REGION:-eu-central-1}"
ROLE_NAME="${FUNCTION_NAME}-role"
PROMPT_FILE="${1:-}"

cd "$(dirname "$0")/.."
ZIP="$(mktemp -d)/function.zip"
(cd backend && zip -q "$ZIP" lambda_function.py)

echo "1/4 IAM role $ROLE_NAME"
if ! ROLE_ARN=$(aws iam get-role --role-name "$ROLE_NAME" --query Role.Arn --output text 2>/dev/null); then
  ROLE_ARN=$(aws iam create-role --role-name "$ROLE_NAME" \
    --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"lambda.amazonaws.com"},"Action":"sts:AssumeRole"}]}' \
    --query Role.Arn --output text)
  aws iam attach-role-policy --role-name "$ROLE_NAME" \
    --policy-arn arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole
  aws iam put-role-policy --role-name "$ROLE_NAME" --policy-name bedrock-invoke \
    --policy-document file://backend/iam-policy.json
  echo "    waiting 10 s for the new role to be ready"
  sleep 10
fi

echo "2/4 Lambda function $FUNCTION_NAME"
if aws lambda get-function --function-name "$FUNCTION_NAME" >/dev/null 2>&1; then
  aws lambda update-function-code --function-name "$FUNCTION_NAME" --zip-file "fileb://$ZIP" >/dev/null
else
  aws lambda create-function --function-name "$FUNCTION_NAME" --runtime python3.13 \
    --handler lambda_function.lambda_handler --role "$ROLE_ARN" \
    --zip-file "fileb://$ZIP" --timeout 30 >/dev/null
fi
aws lambda wait function-updated-v2 --function-name "$FUNCTION_NAME"

echo "3/4 System prompt"
if [ -n "$PROMPT_FILE" ]; then
  ENV_JSON=$(python3 -c 'import json,sys; print(json.dumps({"Variables":{"SYSTEM_PROMPT":open(sys.argv[1]).read().strip()}}))' "$PROMPT_FILE")
  echo "    from $PROMPT_FILE"
else
  ENV_JSON='{"Variables":{}}'
  echo "    the one in backend/lambda_function.py"
fi
aws lambda update-function-configuration --function-name "$FUNCTION_NAME" --timeout 30 \
  --environment "$ENV_JSON" >/dev/null
aws lambda wait function-updated-v2 --function-name "$FUNCTION_NAME"

echo "4/4 Function URL"
if ! URL=$(aws lambda get-function-url-config --function-name "$FUNCTION_NAME" --query FunctionUrl --output text 2>/dev/null); then
  URL=$(aws lambda create-function-url-config --function-name "$FUNCTION_NAME" --auth-type NONE \
    --cors '{"AllowOrigins":["*"],"AllowHeaders":["content-type"],"AllowMethods":["POST"]}' \
    --query FunctionUrl --output text)
  aws lambda add-permission --function-name "$FUNCTION_NAME" --statement-id public-url \
    --action lambda:InvokeFunctionUrl --principal "*" --function-url-auth-type NONE >/dev/null
  aws lambda add-permission --function-name "$FUNCTION_NAME" --statement-id public-invoke \
    --action lambda:InvokeFunction --principal "*" >/dev/null
fi
echo "$URL" > .function-url

echo
echo "Done. Your Function URL:"
echo "  $URL"
echo "Paste it into API_URL in frontend/app.html, then open that file in your browser."
echo "This URL is public. Run ./scripts/cleanup.sh when you are finished."
