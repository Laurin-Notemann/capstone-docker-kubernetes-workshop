# Task 4: CD Pipeline with GitHub Actions

## Goal

Create a CI/CD pipeline that automatically builds, pushes, and deploys your application when you push to the main branch.

## Prerequisites

- GitHub account
- Docker Hub account
- Completed tasks 1-3
- Server with Traefik running

## Setup

Create a new GitHub repository with the contents of this folder.

```bash
# Initialize git repository
cd task-4-cd-pipeline
git init
git add .
git commit -m "Initial commit"

# Create repository on GitHub, then:
git remote add origin https://github.com/<YOUR_USERNAME>/<REPO_NAME>.git
git push -u origin main
```

## Task

### 1. Configure GitHub Secrets

Go to your repository Settings > Secrets and variables > Actions.

Add these secrets:

- `DOCKER_USERNAME`: Your Docker Hub username
- `DOCKER_PASSWORD`: Your Docker Hub password or access token
- `SERVER_IP`: Your server IP address
- `SSH_PRIVATE_KEY`: Your private SSH key (content of ~/.ssh/id_rsa)

### 2. Create Workflow File

Create `.github/workflows/deploy.yml` in your repository:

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
          tags: ${{ secrets.DOCKER_USERNAME }}/cd-app:${{ github.sha }}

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
          ssh-keyscan -H ${{ secrets.SERVER_IP }} >> ~/.ssh/known_hosts

      - name: Copy docker-compose.yml to server
        run: |
          scp docker-compose.yml root@${{ secrets.SERVER_IP }}:/opt/cd-app/docker-compose.yml

      - name: Deploy with docker compose
        run: |
          ssh root@${{ secrets.SERVER_IP }} << EOF
            cd /opt/cd-app
            export DOCKER_IMAGE=${{ secrets.DOCKER_USERNAME }}/cd-app:${{ github.sha }}
            docker compose pull
            docker compose up -d
          EOF
```

### 3. Update Domain

Replace `cd.yourdomain.com` in `docker-compose.yml` with your actual domain.

### 4. Create Directory on Server

Before the first deployment, create the app directory on your server:

```bash
ssh root@<SERVER_IP> "mkdir -p /opt/cd-app"
```

### 5. Push and Watch

Make a change to the code, commit, and push:

```bash
git add .
git commit -m "Trigger deployment"
git push
```

Go to the Actions tab on GitHub to watch the deployment.

### 6. Verify

Visit `https://cd.yourdomain.com` after the workflow completes.

## Verification

- Push triggers the workflow
- Image is built and pushed to Docker Hub
- docker-compose.yml is copied to the server
- Application is deployed with docker compose

## Tips

- Use access tokens instead of passwords for Docker Hub
- Keep SSH keys secure, never commit them
- Use environment-specific secrets for staging/production
- The `DOCKER_IMAGE` environment variable controls which image version is deployed

## Useful Commands

```bash
# View GitHub Actions logs
# (In the GitHub web interface)

# Check deployment on server
ssh root@<SERVER_IP> "cd /opt/cd-app && docker compose ps"

# View container logs on server
ssh root@<SERVER_IP> "cd /opt/cd-app && docker compose logs -f"

# Restart the application
ssh root@<SERVER_IP> "cd /opt/cd-app && docker compose restart"

# Stop the application
ssh root@<SERVER_IP> "cd /opt/cd-app && docker compose down"
```
