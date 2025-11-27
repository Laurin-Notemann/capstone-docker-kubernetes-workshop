# Task 3: Traefik Reverse Proxy

## Goal

Set up Traefik as a reverse proxy to route traffic to containers with automatic HTTPS.

## Prerequisites

- Completed task-1 and task-2
- Domain name pointing to your server IP (A record)
- Server SSH access

## Background

Traefik is a modern reverse proxy that:

- Automatically discovers Docker containers
- Handles SSL/TLS certificates via Let's Encrypt
- Routes traffic based on hostnames

## Task

### 1. Copy Files to Server

Copy the provided `docker-compose.yml` and `traefik/` folder to your server:

```bash
scp -r ./* root@<SERVER_IP>:/root/traefik-setup/
```

### 2. Configure Domain

Edit `docker-compose.yml` on the server and replace:

- `your-email@example.com` with your email (for Let's Encrypt)
- `app.yourdomain.com` with your actual domain

### 3. Start Traefik

```bash
ssh root@<SERVER_IP>
cd /root/traefik-setup
docker compose up -d
```

### 4. Deploy an Application

Create a new docker-compose file for your app with Traefik labels:

```yaml
services:
  myapp:
    image: <YOUR_USERNAME>/my-server:v1
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.myapp.rule=Host(`app.yourdomain.com`)"
      - "traefik.http.routers.myapp.entrypoints=websecure"
      - "traefik.http.routers.myapp.tls.certresolver=letsencrypt"
      - "traefik.http.services.myapp.loadbalancer.server.port=3000"
    networks:
      - traefik-public

networks:
  traefik-public:
    external: true
```

### 5. Verify

Visit `https://app.yourdomain.com` - you should see your app with a valid HTTPS certificate.

## Verification

- Traefik dashboard accessible (if enabled)
- Application accessible via HTTPS
- Valid SSL certificate

## Tips

- DNS propagation can take time. Use `dig` or online tools to verify.
- Check Traefik logs: `docker compose logs -f traefik`
- Certificate issues? Check `acme.json` permissions and email validity.

## Useful Commands

```bash
# View Traefik logs
docker compose logs -f traefik

# Check certificate status
docker compose exec traefik cat /letsencrypt/acme.json | jq

# Restart Traefik
docker compose restart traefik

# View routing configuration
docker compose exec traefik traefik healthcheck
```
