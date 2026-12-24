#!/bin/bash

# destroy.sh
# Usage: ./destroy.sh <environment>

set -e

ENVIRONMENT=$1

if [ -z "$ENVIRONMENT" ]; then
  echo "Usage: $0 <environment>"
  exit 1
fi

cd "$(dirname "$0")/../environments/$ENVIRONMENT"

echo "Initializing Terraform..."
terraform init -backend-config="bucket=${TF_STATE_BUCKET:?Set TF_STATE_BUCKET to your state bucket}"

echo "Destroying Terraform-managed infrastructure..."
terraform destroy -auto-approve

echo "Terraform destroy completed."
