#!/usr/bin/env bash
# Shared configuration for the Week 3 labs. Source this file from other scripts.
set -euo pipefail

export AWS_REGION="${AWS_REGION:-eu-central-1}"
export APP_PARAMETER="${APP_PARAMETER:-/week3/dev/app-name}"
export DEMO_SECURE_PARAMETER="${DEMO_SECURE_PARAMETER:-/week3/dev/demo-secret}"

require_aws_cli() {
  command -v aws >/dev/null 2>&1 || { echo "aws CLI v2 is required." >&2; exit 1; }
  aws sts get-caller-identity --query Arn --output text >/dev/null || {
    echo "AWS credentials are unavailable or invalid." >&2
    exit 1
  }
}
