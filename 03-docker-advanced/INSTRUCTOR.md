# Docker Advanced - Instructor Guide

## Prerequisites Check

Before starting:

- Hetzner account with API token (or pre-provisioned VPS)
- Domain name with DNS access
- Docker Hub account
- GitHub account
- Installing terraform https://developer.hashicorp.com/terraform/install

## Infrastructure Setup

### Option 1: Terraform (Recommended)

```bash
cd infrastructure
cp terraform.tfvars.example terraform.tfvars
# Add your Hetzner API token
terraform init
terraform apply
```

### Option 2: Manual Setup

1. Create a Hetzner VPS (CX11 is sufficient)
2. Choose Ubuntu 22.04
3. Add your SSH key
4. Note the IP address

### Post-Setup

Run the helper script to get connection info:

```bash
./scripts/get-server-info.sh
```

To remove the server:

```bash
terraform destroy
```

## Topic 1: SSH Basics

### Key Concepts

**What is SSH?**

SSH (Secure Shell) provides encrypted communication with remote servers. It replaces insecure protocols like telnet.

**SSH Keys vs Passwords**

- Password: Easier to set up, less secure
- Keys: More secure, required for automation

**Key Pair**

- Private key: Stays on your machine, never share
- Public key: Goes on the server

### Teaching Points

```bash
# Connect to server
ssh root@<ip-address>

# Connect with specific key
ssh -i ~/.ssh/my_key root@<ip-address>

# Run a command without interactive shell
ssh root@<ip-address> "docker ps"

# Copy files to server
scp ./file.txt root@<ip-address>:/path/on/server/
```

**~/.ssh/config**

Simplify connections:

```
Host myserver
  HostName 123.45.67.89
  User root
  IdentityFile ~/.ssh/my_key
```

Then: `ssh myserver`

### Task 1: SSH Basics

Students connect to the server and run basic commands.

Common issues:

- Permission denied: Wrong key or key not added to server
- Connection timeout: Firewall or wrong IP

## Topic 2: Docker Hub

#### Key Concepts

Docker Hub is a registry for Docker images. Like npm for Node packages.

**Login**

```bash
docker login
```

**Tag and Push**

```bash
# Tag with your username
docker tag myapp:latest username/myapp:latest

# Push to Docker Hub
docker push username/myapp:latest
```

**Pull on Server**

```bash
ssh root@server "docker pull username/myapp:latest && docker run -d -p 80:3000 username/myapp:latest"
```

**Image Tags**

- `latest`: Mutable, not recommended for production
- Semantic versioning: `v1.0.0`, `v1.0.1`
- Git SHA: `abc123` (immutable, traceable)

### Task 2: Docker Hub

Students build, push, and run their image on the server.

Common issues:

- Not logged in to Docker Hub
- Forgetting to tag with username

## Topic 3: DNS and Reverse Proxies

### DNS Basics

**A Record**: Maps domain to IP

```
example.com -> 123.45.67.89
```

**CNAME**: Alias to another domain

```
www.example.com -> example.com
```

**Wildcard**: Match any subdomain

```
*.example.com -> 123.45.67.89
```

### Reverse Proxy Purpose

- Route multiple services through one IP
- Handle SSL/TLS termination
- Load balancing

### Traefik

Traefik automatically discovers Docker containers and routes traffic.

**Key Concepts**:

- Entrypoints: Ports Traefik listens on (80, 443)
- Routers: Match requests to services
- Services: The actual containers
- Middlewares: Transform requests (redirect, auth)

**Labels**

Containers configure their routing via Docker labels:

```yaml
labels:
  - "traefik.enable=true"
  - "traefik.http.routers.myapp.rule=Host(`app.example.com`)"
  - "traefik.http.services.myapp.loadbalancer.server.port=3000"
```

### Task 3: Traefik

Students set up Traefik and route a container through it.

Domain requirement: Students need a domain pointing to the server IP.

Common issues:

- DNS not propagated yet
- Labels syntax errors
- Network not shared between Traefik and container

## Topic 4: CI/CD with GitHub Actions

### Key Concepts

**CI (Continuous Integration)**: Automatically lint and test on every push

**CD (Continuous Deployment)**: Automatically build deploy after successful CI

### GitHub Actions Basics

Workflow files in `.github/workflows/`:

```yaml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Login to Docker Hub
        uses: docker/login-action@v3
        with:
          username: ${{ secrets.DOCKER_USERNAME }}
          password: ${{ secrets.DOCKER_PASSWORD }}

      - name: Build and push Docker image
        uses: docker/build-push-action@v5
        with:
          context: .
          push: true
          tags: ${{ secrets.DOCKER_USERNAME }}/myapp:${{ github.sha }}

  deploy:
    runs-on: ubuntu-latest
    needs: build
    steps:
      - uses: actions/checkout@v4

      - name: Setup SSH
        run: |
          mkdir -p ~/.ssh
          echo "${{ secrets.SSH_PRIVATE_KEY }}" > ~/.ssh/id_rsa
          chmod 600 ~/.ssh/id_rsa
          ssh-keyscan ${{ secrets.SERVER_IP }} >> ~/.ssh/known_hosts

      - name: Copy docker-compose.yml to server
        run: |
          scp docker-compose.yml root@${{ secrets.SERVER_IP }}:/opt/myapp/docker-compose.yml

      - name: Deploy with docker compose
        run: |
          ssh root@${{ secrets.SERVER_IP }} << EOF
            cd /opt/myapp
            export DOCKER_IMAGE=${{ secrets.DOCKER_USERNAME }}/myapp:${{ github.sha }}
            docker compose pull
            docker compose up -d
          EOF
```

**Key points:**

- `build` job: Builds and pushes the Docker image
- `deploy` job: Runs after build completes (`needs: build`)
- `docker/login-action`: Handles Docker Hub authentication
- `docker/build-push-action`: Builds and pushes in one step, handles caching
- Uses `docker compose` on server for deployment (easier to manage than raw `docker run`)

### Secrets

Store sensitive data in GitHub repository settings:

- DOCKER_USERNAME
- DOCKER_PASSWORD
- SERVER_IP
- SSH_PRIVATE_KEY

### SSH in GitHub Actions

```yaml
- name: Setup SSH
  run: |
    mkdir -p ~/.ssh
    echo "${{ secrets.SSH_PRIVATE_KEY }}" > ~/.ssh/id_rsa
    chmod 600 ~/.ssh/id_rsa
    ssh-keyscan ${{ secrets.SERVER_IP }} >> ~/.ssh/known_hosts
```

### Task 4: CD Pipeline

Students create a GitHub repository and set up automated deployment.

Time-consuming: Allow extra time for this task.

Common issues:

- Secrets not configured correctly
- SSH key format issues
- Permissions on server

## Cleanup

After the workshop:

```bash
cd infrastructure
terraform destroy
```

## Resources

- Hetzner Cloud: https://www.hetzner.com/cloud
- Traefik Documentation: https://doc.traefik.io/traefik/
- GitHub Actions: https://docs.github.com/en/actions
- SSH Guide: https://www.ssh.com/academy/ssh
