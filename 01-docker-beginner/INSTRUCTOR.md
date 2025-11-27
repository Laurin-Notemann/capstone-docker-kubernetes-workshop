# Docker Beginner - Instructor Guide

## Workshop Overview

This workshop covers Docker fundamentals over approximately 4 hours. It assumes no prior Docker knowledge but expects basic command line and web development skills.

## Prerequisites Check

Before starting, verify students have:

- Docker Desktop running (`docker --version`)
- Bun installed (`bun --version`)
- A code editor open

## Topic 1: Shell Environments and Environment Variables

### Key Concepts

**What are environment variables?**

Environment variables are key-value pairs available to processes. They allow configuration without code changes.

```bash
# View all environment variables
env

# View a specific one
echo $PATH
```

In JavaScript runtimes, `process.env` is an object containing all environment variables:

```typescript
const port = process.env.PORT || 3000;
```

**Loading .env files**

The `dotenv` package loads variables from `.env` into `process.env`:

```typescript
import "dotenv/config";
// Now process.env.MY_VAR is available
```

### Teaching Points

- Environment variables exist at the OS level, not in code
- `.env` files are a convenience for development
- Never commit `.env` files to git (use `.env.example` instead)
- Variables can be overridden at runtime: `PORT=5000 bun dev`

### Task 1 Guidance

Students should complete all three sub-tasks to understand:

1. File-based configuration (.env)
2. Runtime override
3. Shell export

### DevOps Environments vs Environment Variables

### Brief Explanation

Clarify the terminology confusion:

- **Environment variables**: Technical mechanism (process.env)
- **DevOps environments**: Conceptual stages (development, staging, production)

Environment variables enable DevOps environments by changing configuration per stage:

```bash
# Development
DATABASE_URL=localhost:5432/dev_db

# Production
DATABASE_URL=prod-server:5432/prod_db
```

## Topic 2: Containers vs Virtual Machines

### Key Concepts

**Virtual Machines**

- Full OS per VM
- Heavy resource usage (GB of RAM each)
- Slow to start (minutes)
- Complete isolation

**Containers**

- Share host OS kernel
- Lightweight (MB of RAM)
- Fast to start (seconds)
- Process-level isolation

**Analogy**

VMs are like separate houses (each with own foundation, plumbing, electrical).
Containers are like apartments (shared building infrastructure, isolated units).

- Docker uses Linux containers (even on macOS/Windows via a Linux VM)
- Containers are processes with isolated filesystems and networks
- Images are blueprints; containers are running instances

### Docker Terminology

### docker-compose vs docker compose

- `docker-compose`: Old standalone tool (v1)
- `docker compose`: Built into Docker CLI (v2, current)

Both work the same way. The hyphenated version is deprecated but still common in documentation.

### Docker Engine vs Docker Desktop

- **Docker Engine**: The core runtime (daemon + CLI)
- **Docker Desktop**: GUI wrapper + Engine + Linux VM (for macOS/Windows)

On macOS and Windows, Docker Desktop runs a hidden Linux VM because containers require a Linux kernel. This is why Docker Desktop uses significant resources.

## Topic 3: Dockerfile Basics

### Key Commands

```dockerfile
FROM oven/bun:1.3-alpine    # Base image
WORKDIR /app           # Set working directory
COPY . .               # Copy files from host to container
RUN bun install        # Execute command during build
EXPOSE 3000            # Document which port (does not publish)
CMD ["bun", "start"]   # Default command when container runs
```

**FROM**

- Every Dockerfile starts with FROM
- `alpine` variants are smaller (5MB vs 900MB for full Node)
- Tags specify version: `oven/bun:1.3-alpine` vs `oven/bun:latest`

**COPY vs ADD**

- COPY: Simple file copy (prefer this)
- ADD: Can extract archives, fetch URLs (avoid unless needed)

**RUN vs CMD**

- RUN: Executes during build (installing packages)
- CMD: Executes when container starts

**Layer Caching**
Each instruction creates a layer. Docker caches unchanged layers.

```dockerfile
# Good: Dependencies cached unless package.json changes
COPY package.json bun.lockb ./
RUN bun install
COPY . .

# Bad: Any file change invalidates cache
COPY . .
RUN bun install
```

**EXPOSE**
Documentation only. Does not publish ports. Use `-p` flag or docker-compose ports.

### Common mistakes:

- Missing WORKDIR (files end up in root)
- Forgetting to install dependencies
- Using CMD with wrong syntax (shell vs exec form)

### Basic Docker Commands

**docker build**

Builds an image from a Dockerfile.

```bash
# Build image with tag
docker build -t myapp .

# Build with specific tag/version
docker build -t myapp:v1 .

# Build from different directory
docker build -t myapp -f path/to/Dockerfile .
```

The `-t` flag tags the image with a name. The `.` at the end specifies the build context (current directory).

**docker run**

Creates and starts a container from an image.

```bash
# Basic run
docker run myapp

# Run with port mapping (host:container)
docker run -p 3000:3000 myapp

# Run in detached mode (background)
docker run -d -p 3000:3000 myapp

# Run with environment variable
docker run -e PORT=4000 -p 4000:4000 myapp

# Run with a name
docker run --name my-container -p 3000:3000 myapp

# Run and remove container when it stops
docker run --rm -p 3000:3000 myapp
```

**Other useful commands**

```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# Stop a container
docker stop <container-id or name>

# Remove a container
docker rm <container-id or name>

# List images
docker images

# Remove an image
docker rmi <image-name>

# View container logs
docker logs <container-id or name>

# Follow logs in real-time
docker logs -f <container-id or name>
```

## Topic 4: Docker Compose

### Why Docker Compose?

Compare:

```bash
docker run -d -p 3000:3000 -e NODE_ENV=production -e DB_URL=... --name app myapp
```

vs:

```yaml
services:
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - DB_URL=...
```

### Key Commands

```bash
docker compose up        # Start services
docker compose up -d     # Start detached
docker compose down      # Stop and remove
docker compose logs -f   # Follow logs
docker compose up --build  # Rebuild images
docker compose ps        # List services
```

### The provided Dockerfile has intentional issues:

1. Old Node version (should use Bun instead)
2. Missing WORKDIR
3. COPY before dependency install (bad caching)
4. Wrong port in EXPOSE
5. Trying to run TypeScript directly with node (should use bun)

## Resources

- Docker Getting Started: https://docs.docker.com/get-started/
- Dockerfile Reference: https://docs.docker.com/engine/reference/builder/
- Docker Compose Reference: https://docs.docker.com/compose/compose-file/
- Best Practices: https://docs.docker.com/develop/develop-images/dockerfile_best-practices/
