#!/usr/bin/env bash
# Request a public ACM certificate and print its DNS validation CNAMEs.
# This does not register a domain or change DNS records.
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/00-env.sh"
require_aws_cli

: "${DOMAIN_NAME:?Set DOMAIN_NAME to a domain you own, e.g. api.example.com}"
STATE_DIR="${WEEK3_AWS_STATE_DIR:-${TMPDIR:-/tmp}/week3-aws}"
mkdir -p "$STATE_DIR"
chmod 700 "$STATE_DIR"

cert_arn="$(aws acm request-certificate \
  --domain-name "$DOMAIN_NAME" \
  --validation-method DNS \
  --idempotency-token "$(od -An -N16 -tx1 /dev/urandom | tr -d ' \n')" \
  --tags Key=Project,Value=aws-data-protection Key=Week,Value=3 \
  --region "$AWS_REGION" \
  --query CertificateArn --output text)"
printf '%s\n' "$cert_arn" > "$STATE_DIR/acm-certificate-arn"
chmod 600 "$STATE_DIR/acm-certificate-arn"
printf 'Requested ACM certificate: %s\n' "$cert_arn"
echo 'Add the following CNAME record(s) at your authoritative DNS provider:'
aws acm describe-certificate --certificate-arn "$cert_arn" --region "$AWS_REGION" \
  --query 'Certificate.DomainValidationOptions[].ResourceRecord' --output table
cat <<'NOTE'
Keep the ACM validation CNAME in DNS after issuance so ACM can renew the certificate.
The certificate is not attached to an AWS service by this script.
NOTE
