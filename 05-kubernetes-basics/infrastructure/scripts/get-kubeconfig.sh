#!/bin/bash

# Get kubeconfig for the workshop cluster

cd "$(dirname "$0")/.."

PROJECT_ID=$(terraform output -raw 2>/dev/null | grep -v "^$" || echo "")

if [ -z "$PROJECT_ID" ]; then
  echo "Error: Could not get project ID from terraform output"
  echo "Make sure terraform has been applied"
  exit 1
fi

echo "Getting credentials for k8s-workshop cluster..."
eval "$(terraform output -raw get_credentials_command)"

echo ""
echo "Credentials configured. Test with:"
echo "  kubectl get nodes"
