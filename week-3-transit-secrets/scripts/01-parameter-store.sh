#!/usr/bin/env bash
# Create or update harmless demo values only; never pass a real credential here.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/00-env.sh"
require_aws_cli

aws ssm put-parameter \
  --name "$APP_PARAMETER" --type String --value 'week3-demo-api' \
  --overwrite --region "$AWS_REGION" >/dev/null

echo "Created/updated non-secret configuration: $APP_PARAMETER"
echo "Creating SecureString demonstration value (not a real credential)."
aws ssm put-parameter \
  --name "$DEMO_SECURE_PARAMETER" --type SecureString \
  --value 'week3-demo-only-value' --overwrite --region "$AWS_REGION" >/dev/null

aws ssm get-parameter --name "$APP_PARAMETER" --region "$AWS_REGION" \
  --query 'Parameter.{Name:Name,Type:Type,Version:Version}' --output table
aws ssm get-parameter --name "$DEMO_SECURE_PARAMETER" --region "$AWS_REGION" \
  --with-decryption --query 'Parameter.{Name:Name,Type:Type,Version:Version}' --output table
