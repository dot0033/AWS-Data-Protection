#!/usr/bin/env bash
# Delete the Week 3 VPN stack to stop its provisioned connection charges.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/00-env.sh"
require_aws_cli
STACK_NAME="${STACK_NAME:-dp-week3-site-to-site-vpn}"
[[ "$STACK_NAME" == dp-week3-* ]] || { echo 'STACK_NAME must start with dp-week3-.' >&2; exit 1; }
aws cloudformation describe-stacks --stack-name "$STACK_NAME" --region "$AWS_REGION" >/dev/null
printf 'This deletes the CloudFormation stack %s and its VPN resources in %s.\n' "$STACK_NAME" "$AWS_REGION"
read -r -p 'Type DELETE-WEEK3-VPN to continue: ' confirmation
[[ "$confirmation" == 'DELETE-WEEK3-VPN' ]] || { echo 'Cancelled.'; exit 1; }
aws cloudformation delete-stack --stack-name "$STACK_NAME" --region "$AWS_REGION"
aws cloudformation wait stack-delete-complete --stack-name "$STACK_NAME" --region "$AWS_REGION"
STATE_DIR="${WEEK3_AWS_STATE_DIR:-${TMPDIR:-/tmp}/week3-aws}"
rm -f "$STATE_DIR/site-to-site-vpn-configuration.xml"
echo 'VPN stack deleted.'
