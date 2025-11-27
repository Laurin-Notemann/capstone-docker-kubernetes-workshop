terraform {
  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.45"
    }
  }
}

provider "hcloud" {
  token = var.hcloud_token
}

resource "hcloud_ssh_key" "workshop" {
  name       = "docker-workshop-key"
  public_key = var.ssh_public_key
}

resource "hcloud_server" "workshop" {
  name        = "docker-workshop"
  server_type = var.server_type
  image       = "ubuntu-22.04"
  location    = var.location
  ssh_keys    = [hcloud_ssh_key.workshop.id]

  # Docker is pre-installed via user_data script below
  user_data = <<-EOF
    #!/bin/bash
    set -x  # Print commands
    exec > >(tee /var/log/user-data.log) 2>&1
    
    echo "Starting Docker installation..."
    
    # Set non-interactive mode for apt
    export DEBIAN_FRONTEND=noninteractive
    
    # Install prerequisites
    apt-get update -y
    apt-get install -y ca-certificates curl gnupg
    
    # Add Docker's official GPG key
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg
    
    # Add Docker repository
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
    
    # Update package list with new repo
    apt-get update -y
    
    # Install Docker and Docker Compose
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    
    # Enable and start Docker service
    systemctl enable docker
    systemctl start docker
    
    # Wait a moment for Docker to fully start
    sleep 5
    
    # Verify Docker is running
    systemctl status docker --no-pager || true
    
    # Allow Docker to run without sudo for root
    usermod -aG docker root || true
    
    # Install commonly used tools
    apt-get install -y git htop
    
    # Verify Docker installation
    docker --version
    docker compose version
    
    echo "Docker installation completed successfully!"
  EOF
}
