#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v terraform >/dev/null 2>&1; then
  echo "Error: terraform is not installed or not in PATH." >&2
  exit 1
fi

if ! command -v aws >/dev/null 2>&1; then
  echo "Error: aws CLI is not installed or not in PATH." >&2
  exit 1
fi

if [[ $# -eq 0 ]]; then
  cat <<'EOF'
Usage:
  scripts/tf.sh <terraform-subcommand> [args...]

Examples:
  scripts/tf.sh init
  scripts/tf.sh plan -refresh=false -out=tfplan
  scripts/tf.sh apply tfplan

Optional environment variables:
  AWS_PROFILE   AWS profile name to use before exporting credentials.
  AWS_REGION    Region override for Terraform/AWS SDK.
EOF
  exit 1
fi

if [[ -n "${AWS_PROFILE:-}" ]]; then
  export AWS_PROFILE
fi

if [[ -n "${AWS_REGION:-}" ]]; then
  export AWS_REGION
fi

# Export short-lived credentials resolved by AWS CLI so Terraform uses
# the same auth context as aws sts get-caller-identity.
eval "$(aws configure export-credentials --format env)"

# Disable IMDS fallback in local shells to avoid credential lookup delays/noise.
export AWS_EC2_METADATA_DISABLED=true

exec terraform -chdir="$ROOT_DIR" "$@"
