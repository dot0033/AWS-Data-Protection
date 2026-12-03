#!/usr/bin/env bash
# Deletes only the two named Week 3 demonstration parameters.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/00-env.sh"
require_aws_cli

cat <<PROMPT
This deletes only these SSM parameters in $AWS_REGION:
  $APP_PARAMETER
  $DEMO_SECURE_PARAMETER
PROMPT
read -r -p 'Type DELETE-WEEK3-DEMO to continue: ' confirmation
[[ "$confirmation" == 'DELETE-WEEK3-DEMO' ]] || { echo "Cancelled."; exit 1; }
aws ssm delete-parameters --names "$APP_PARAMETER" "$DEMO_SECURE_PARAMETER" --region "$AWS_REGION"
