# Task 2: Docker Hub

## Goal

Build a Docker image locally, push it to Docker Hub, and run it on the remote server.

## Prerequisites

- Docker Hub account (https://hub.docker.com)
- Server IP address

## Setup

```bash
bun install
bun dev
```

Verify the server runs at http://localhost:3000

## Task

### 1. Login to Docker Hub

```bash
docker login
```

Enter your Docker Hub username and password.

### 2. Build the Image

```bash
docker build -t my-server .
```

Note: You need to create a Dockerfile first based on your knowledge from previous workshops.

### 3. Tag for Docker Hub

```bash
docker tag my-server <YOUR_USERNAME>/my-server:v1
```

Replace `<YOUR_USERNAME>` with your Docker Hub username.

### 4. Push to Docker Hub

```bash
docker push <YOUR_USERNAME>/my-server:v1
```

### 5. Run on Remote Server

SSH into your server and pull/run the image:

```bash
ssh root@<SERVER_IP>

# On the server:
docker pull <YOUR_USERNAME>/my-server:v1
docker run -d -p 80:3000 <YOUR_USERNAME>/my-server:v1
```

### 6. Verify

Visit `http://<SERVER_IP>` in your browser.

## Verification

- Image pushed to Docker Hub
- Image pulled and running on server
- Accessible via browser

## Tips

- Use meaningful tags: `v1`, `v1.0.0`, git commit SHA
- Avoid using `latest` tag in production
- Docker Hub has rate limits for anonymous pulls

## Useful Commands

```bash
# List local images
docker images

# Remove local image
docker rmi <image>

# View image history
docker history <image>

# Inspect image
docker inspect <image>
```
