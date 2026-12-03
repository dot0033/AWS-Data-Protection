#!/usr/bin/env bash
# Delete only the ACM certificate ARN recorded by script 03.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/00-env.sh"
require_aws_cli
STATE_DIR="${WEEK3_AWS_STATE_DIR:-${TMPDIR:-/tmp}/week3-aws}"
ARN_FILE="$STATE_DIR/acm-certificate-arn"
[[ -s "$ARN_FILE" ]] || { echo "No recorded Week 3 certificate ARN found." >&2; exit 1; }
cert_arn="$(<"$ARN_FILE")"
printf 'This deletes only the recorded certificate in %s:\n%s\n' "$AWS_REGION" "$cert_arn"
read -r -p 'Type DELETE-WEEK3-CERTIFICATE to continue: ' confirmation
[[ "$confirmation" == 'DELETE-WEEK3-CERTIFICATE' ]] || { echo 'Cancelled.'; exit 1; }
aws acm delete-certificate --certificate-arn "$cert_arn" --region "$AWS_REGION"
rm -f "$ARN_FILE"
echo 'Certificate deleted.'
