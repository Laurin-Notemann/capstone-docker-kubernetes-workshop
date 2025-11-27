#!/bin/bash

# Get server information from Terraform state

cd "$(dirname "$0")/.."

if [ ! -f "terraform.tfstate" ]; then
  echo "Error: terraform.tfstate not found"
  echo "Run 'terraform apply' first"
  exit 1
fi

echo "=== Docker Workshop Server Info ==="
echo ""
echo "Server IP:"
terraform output -raw server_ip
echo ""
echo ""
echo "SSH Command:"
terraform output -raw ssh_command
echo ""
echo ""
echo "Server Status:"
terraform output -raw server_status
echo ""
echo ""
echo "=== Quick Commands ==="
echo ""
echo "Connect to server:"
echo "  $(terraform output -raw ssh_command)"
echo ""
echo "Copy file to server:"
echo "  scp ./myfile.txt root@$(terraform output -raw server_ip):/root/"
echo ""
echo "Run command on server:"
echo "  ssh root@$(terraform output -raw server_ip) 'docker ps'"
