# Docker Advanced - Instructor Guide

## Workshop Overview

This workshop covers deploying Docker applications to a VPS, including SSH, Docker Hub, reverse proxies with Traefik, and CI/CD pipelines. Students will deploy real applications to the internet.

---

## Prerequisites Check

Before starting:

- [Hetzner account](https://www.hetzner.com/cloud) with API token (or pre-provisioned VPS)
- Domain name with DNS access
- [Docker Hub account](https://hub.docker.com/)
- [GitHub account](https://github.com/)
- [Terraform installed](https://developer.hashicorp.com/terraform/install)

---

## Infrastructure Setup

### Option 1: Terraform (Recommended)

[Terraform](https://www.terraform.io/) automates infrastructure provisioning:

```bash
cd infrastructure
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your Hetzner API token
terraform init
terraform apply
```

**What Terraform creates:**
- Hetzner VPS with Ubuntu
- Docker pre-installed
- SSH key configured
- Firewall rules (ports 22, 80, 443)

### Option 2: Manual Setup

1. Log into [Hetzner Cloud Console](https://console.hetzner.cloud/)
2. Create a new project
3. Add your SSH public key (Security > SSH Keys)
4. Create a server:
   - Location: Any (Falkenstein is cheapest)
   - Image: Ubuntu 22.04
   - Type: CX11 (2GB RAM, sufficient for workshop)
   - SSH Key: Select your key
5. Note the IP address

**Install Docker on new server:**

```bash
ssh root@<IP>
curl -fsSL https://get.docker.com | sh
```

### Post-Setup

Run the helper script to get connection info:

```bash
./scripts/get-server-info.sh
```

To remove the server (important to avoid costs!):

```bash
terraform destroy
```

---

## Topic 1: SSH Basics

### What is SSH?

[SSH (Secure Shell)](https://www.ssh.com/academy/ssh) provides encrypted communication with remote servers. It replaced insecure protocols like telnet and rlogin.

**How SSH works:**

```
┌─────────────┐                    ┌─────────────┐
│  Your PC    │ ←── Encrypted ───→ │   Server    │
│             │     Connection     │             │
│ Private Key │                    │ Public Key  │
└─────────────┘                    └─────────────┘
```

### SSH Keys vs Passwords

| Aspect | Password | SSH Keys |
|--------|----------|----------|
| Security | Vulnerable to brute force | Cryptographically secure |
| Automation | Requires interactive input | Can be used in scripts |
| Management | Easy to share (bad) | Key per device (good) |
| Revocation | Change password everywhere | Remove one public key |

**Key Pair Components:**

- **Private key** (`~/.ssh/id_rsa` or `~/.ssh/id_ed25519`): Stays on your machine. **Never share this.**
- **Public key** (`~/.ssh/id_rsa.pub`): Goes on servers in `~/.ssh/authorized_keys`

### Generating SSH Keys

```bash
# Generate Ed25519 key (recommended, more secure)
ssh-keygen -t ed25519 -C "your_email@example.com"

# Generate RSA key (legacy, wider compatibility)
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"

# Keys are saved in ~/.ssh/
ls ~/.ssh/
# id_ed25519 (private) and id_ed25519.pub (public)
```

### Essential SSH Commands

```bash
# Connect to server
ssh root@<ip-address>

# Connect with specific key
ssh -i ~/.ssh/my_key root@<ip-address>

# Run a command without interactive shell
ssh root@<ip-address> "docker ps"

# Run multiple commands
ssh root@<ip-address> "cd /app && docker compose up -d"

# Copy files to server (local → remote)
scp ./file.txt root@<ip-address>:/path/on/server/

# Copy files from server (remote → local)
scp root@<ip-address>:/path/on/server/file.txt ./

# Copy entire directory
scp -r ./myapp root@<ip-address>:/opt/
```

### SSH Config File

The `~/.ssh/config` file simplifies connections:

```
# ~/.ssh/config
Host myserver
    HostName 123.45.67.89
    User root
    IdentityFile ~/.ssh/id_ed25519

Host production
    HostName prod.example.com
    User deploy
    IdentityFile ~/.ssh/deploy_key
    Port 2222
```

Now you can use:

```bash
ssh myserver              # Instead of: ssh -i ~/.ssh/id_ed25519 root@123.45.67.89
scp file.txt myserver:/opt/  # Instead of: scp -i ~/.ssh/id_ed25519 file.txt root@123.45.67.89:/opt/
```

### Task 1: SSH Basics

Students connect to the server and run basic commands.

**Common issues:**

| Problem | Cause | Solution |
|---------|-------|----------|
| Permission denied | Wrong key | Specify key with `-i` |
| Permission denied | Key not on server | Add public key to `authorized_keys` |
| Connection timeout | Firewall | Check server firewall rules |
| Connection refused | SSH not running | Start sshd service |
| Host key verification failed | Server rebuilt | Remove old key from `~/.ssh/known_hosts` |

---

## Topic 2: Docker Hub

### What is Docker Hub?

[Docker Hub](https://hub.docker.com/) is the default registry for Docker images. Think of it as npm for container images.

**Registry hierarchy:**

```
registry.example.com/namespace/repository:tag
       │                 │          │       │
   Registry          Username   Image    Version
```

Docker Hub is the default registry, so:
- `nginx` = `docker.io/library/nginx:latest`
- `username/myapp` = `docker.io/username/myapp:latest`

### Docker Hub Account Types

| Type | Price | Private Repos | Features |
|------|-------|---------------|----------|
| Free | $0 | 1 | Basic features |
| Pro | $5/mo | Unlimited | Vulnerability scanning |
| Team | $7/user/mo | Unlimited | Team management |

### Authentication

```bash
# Interactive login
docker login

# Login with access token (recommended for CI)
echo $DOCKER_TOKEN | docker login -u username --password-stdin

# Logout
docker logout
```

**Access Tokens** (recommended over passwords):
1. Go to Docker Hub → Account Settings → Security
2. Create new access token with appropriate permissions
3. Use token instead of password

### Image Tagging Strategy

```bash
# Build with tag
docker build -t username/myapp:v1.0.0 .

# Add additional tags
docker tag username/myapp:v1.0.0 username/myapp:latest
docker tag username/myapp:v1.0.0 username/myapp:v1

# Push all tags
docker push username/myapp:v1.0.0
docker push username/myapp:latest
docker push username/myapp:v1
```

**Tagging best practices:**

| Tag Type | Example | Use Case |
|----------|---------|----------|
| `latest` | `myapp:latest` | Development only (mutable, dangerous) |
| Semantic | `myapp:v1.2.3` | Production releases |
| Git SHA | `myapp:abc123f` | Immutable, traceable to commit |
| Branch | `myapp:main` | CI/CD pipelines |
| Date | `myapp:2024-01-15` | Daily builds |

### Complete Push Workflow

```bash
# 1. Build the image
docker build -t myapp:latest .

# 2. Tag for Docker Hub
docker tag myapp:latest username/myapp:v1.0.0
docker tag myapp:latest username/myapp:latest

# 3. Login to Docker Hub
docker login

# 4. Push to registry
docker push username/myapp:v1.0.0
docker push username/myapp:latest

# 5. Deploy on server
ssh root@server "docker pull username/myapp:v1.0.0 && \
  docker stop myapp || true && \
  docker rm myapp || true && \
  docker run -d --name myapp -p 80:3000 username/myapp:v1.0.0"
```

### Task 2: Docker Hub

Students build, push, and run their image on the server.

**Common issues:**

| Problem | Cause | Solution |
|---------|-------|----------|
| denied: access forbidden | Not logged in | Run `docker login` |
| repository does not exist | Wrong username in tag | Tag with your username |
| manifest unknown | Tag doesn't exist | Push before pulling |

---

## Topic 3: DNS and Reverse Proxies

### DNS Fundamentals

The [Domain Name System (DNS)](https://www.cloudflare.com/learning/dns/what-is-dns/) translates domain names to IP addresses.

**Common Record Types:**

| Record | Purpose | Example |
|--------|---------|---------|
| A | Domain → IPv4 | `example.com → 93.184.216.34` |
| AAAA | Domain → IPv6 | `example.com → 2606:2800:220:1:...` |
| CNAME | Domain → Domain | `www.example.com → example.com` |
| MX | Mail server | `example.com → mail.example.com` |
| TXT | Text data | SPF, DKIM, verification |

**Wildcard Records:**

```
*.example.com → 123.45.67.89
```

This allows any subdomain (`app.example.com`, `api.example.com`, etc.) to point to the same IP.

**DNS Propagation:**

DNS changes can take 1-48 hours to propagate globally. Check propagation status at [whatsmydns.net](https://www.whatsmydns.net/).

### Why Reverse Proxies?

Without a reverse proxy:
- Each service needs its own IP or port
- Manual SSL certificate management
- No load balancing

With a reverse proxy:
```
                    ┌─── app.example.com ──→ Container A (port 3000)
                    │
Internet → Traefik ─┼─── api.example.com ──→ Container B (port 8080)
                    │
                    └─── www.example.com ─→ Container C (port 80)
```

**Benefits:**
- Multiple services on one IP
- Automatic SSL with Let's Encrypt
- Load balancing
- Centralized logging
- Request transformation

### Traefik Overview

[Traefik](https://doc.traefik.io/traefik/) is a modern reverse proxy designed for microservices and containers.

**Key Concepts:**

| Concept | Description |
|---------|-------------|
| **Entrypoints** | Ports Traefik listens on (80, 443) |
| **Routers** | Rules that match incoming requests |
| **Services** | The actual backend (containers) |
| **Middlewares** | Transform requests (auth, redirect, rate limit) |
| **Providers** | Configuration sources (Docker, files, Kubernetes) |

**How Traefik discovers containers:**

```yaml
# docker-compose.yml
services:
  traefik:
    image: traefik:v2.10
    command:
      - "--providers.docker=true"
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock
```

Traefik reads Docker labels from containers to configure routing automatically.

### Traefik Docker Labels

```yaml
services:
  myapp:
    image: myapp:latest
    labels:
      # Enable Traefik for this container
      - "traefik.enable=true"

      # Router: Match requests by hostname
      - "traefik.http.routers.myapp.rule=Host(`app.example.com`)"

      # Router: Use HTTPS entrypoint
      - "traefik.http.routers.myapp.entrypoints=websecure"

      # Router: Enable TLS
      - "traefik.http.routers.myapp.tls=true"

      # Router: Use Let's Encrypt
      - "traefik.http.routers.myapp.tls.certresolver=letsencrypt"

      # Service: Container port
      - "traefik.http.services.myapp.loadbalancer.server.port=3000"
```

### Let's Encrypt with Traefik

[Let's Encrypt](https://letsencrypt.org/) provides free SSL certificates.

```yaml
# traefik.yml or docker-compose command
services:
  traefik:
    image: traefik:v2.10
    command:
      - "--entrypoints.web.address=:80"
      - "--entrypoints.websecure.address=:443"
      - "--certificatesresolvers.letsencrypt.acme.email=you@example.com"
      - "--certificatesresolvers.letsencrypt.acme.storage=/letsencrypt/acme.json"
      - "--certificatesresolvers.letsencrypt.acme.httpchallenge.entrypoint=web"
    volumes:
      - ./letsencrypt:/letsencrypt
```

### Task 3: Traefik

Students set up Traefik and route a container through it.

**Requirements:**
- Domain pointing to server IP
- DNS propagated (check with `nslookup domain.com`)

**Common issues:**

| Problem | Cause | Solution |
|---------|-------|----------|
| 404 Not Found | Router not matching | Check Host rule and labels |
| 502 Bad Gateway | Container not reachable | Verify network and port |
| SSL error | Let's Encrypt rate limit | Use staging first, wait if limited |
| Labels not working | Wrong network | Both containers must share network |

---

## Topic 4: CI/CD with GitHub Actions

### CI/CD Concepts

**Continuous Integration (CI):**
- Automatically run on every push
- Lint, test, build
- Catch errors early

**Continuous Deployment (CD):**
- Automatically deploy after CI passes
- Push to registry
- Update production

### GitHub Actions Overview

[GitHub Actions](https://docs.github.com/en/actions) runs workflows defined in `.github/workflows/`.

**Workflow structure:**

```yaml
name: CI/CD Pipeline        # Workflow name

on:                         # Trigger events
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:                       # Jobs to run
  test:                     # Job name
    runs-on: ubuntu-latest  # Runner type
    steps:                  # Steps in job
      - uses: actions/checkout@v4
      - run: npm test

  deploy:
    runs-on: ubuntu-latest
    needs: test             # Wait for test job
    if: github.ref == 'refs/heads/main'  # Only on main
    steps:
      - run: ./deploy.sh
```

### Complete CI/CD Workflow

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

### Key GitHub Actions

| Action | Purpose |
|--------|---------|
| [actions/checkout@v4](https://github.com/actions/checkout) | Clone repository |
| [docker/login-action@v3](https://github.com/docker/login-action) | Docker registry login |
| [docker/build-push-action@v5](https://github.com/docker/build-push-action) | Build and push images |
| [docker/setup-buildx-action@v3](https://github.com/docker/setup-buildx-action) | Advanced build features |

### GitHub Secrets

Store sensitive data in Settings → Secrets and variables → Actions.

**Required secrets:**

| Secret | Description |
|--------|-------------|
| `DOCKER_USERNAME` | Docker Hub username |
| `DOCKER_PASSWORD` | Docker Hub access token |
| `SERVER_IP` | VPS IP address |
| `SSH_PRIVATE_KEY` | Content of `~/.ssh/id_rsa` |

**Adding secrets:**

1. Go to repository Settings
2. Secrets and variables → Actions
3. New repository secret
4. Name and value

### SSH Key for GitHub Actions

Generate a dedicated key pair:

```bash
# Generate key for CI/CD
ssh-keygen -t ed25519 -f ~/.ssh/github_actions -N ""

# Add public key to server
cat ~/.ssh/github_actions.pub | ssh root@server "cat >> ~/.ssh/authorized_keys"

# Copy private key content to GitHub secret
cat ~/.ssh/github_actions
```

### Task 4: CD Pipeline

Students create a GitHub repository and set up automated deployment.

**Steps:**
1. Create GitHub repository
2. Add secrets
3. Create workflow file
4. Push code
5. Watch Actions tab
6. Verify deployment

**Common issues:**

| Problem | Cause | Solution |
|---------|-------|----------|
| SSH connection failed | Key format | Ensure entire key including headers |
| Permission denied | Key not on server | Add public key to authorized_keys |
| Docker push failed | Wrong credentials | Verify DOCKER_PASSWORD is access token |
| Container not starting | Wrong image name | Check DOCKER_USERNAME matches |

---

## Cleanup

**Important:** Cloud resources cost money. Destroy after workshop!

```bash
cd infrastructure
terraform destroy
```

Or manually delete the server in Hetzner Cloud Console.

---

## Common Student Questions

**Q: Why use SSH keys instead of passwords?**
A: Keys are more secure (can't be brute-forced), required for automation, and can be revoked individually.

**Q: What's the difference between Docker Hub and GitHub Container Registry?**
A: Both are container registries. Docker Hub is the default (no prefix needed). GitHub Container Registry (`ghcr.io`) integrates better with GitHub Actions.

**Q: Why do I need a reverse proxy?**
A: To run multiple services on one server with different domains, handle SSL certificates automatically, and provide load balancing.

**Q: How do I debug a failed GitHub Actions workflow?**
A: Check the Actions tab for logs. Add `run: env` to see environment variables. Use `ssh -v` for verbose SSH output.

---

## Resources

- [SSH Academy](https://www.ssh.com/academy/ssh) - Comprehensive SSH guide
- [Docker Hub Documentation](https://docs.docker.com/docker-hub/)
- [Traefik Documentation](https://doc.traefik.io/traefik/)
- [Let's Encrypt](https://letsencrypt.org/) - Free SSL certificates
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Hetzner Cloud](https://www.hetzner.com/cloud) - VPS provider
- [Terraform Hetzner Provider](https://registry.terraform.io/providers/hetznercloud/hcloud/latest/docs)
