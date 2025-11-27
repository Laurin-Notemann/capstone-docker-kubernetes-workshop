# Docker Beginner - Instructor Guide

## Workshop Overview

This workshop covers Docker fundamentals over approximately 4 hours. It assumes no prior Docker knowledge but expects basic command line and web development skills.

## Prerequisites Check

Before starting, verify students have:

- Docker Desktop running (`docker --version`)
- Bun installed (`bun --version`)
- A code editor open

---

## Topic 1: Shell Environments and Environment Variables

### Key Concepts

**What are environment variables?**

Environment variables are key-value pairs stored at the operating system level and available to all processes. They provide a way to configure applications without changing code.

Common uses:
- API keys and secrets
- Database connection strings
- Feature flags
- Port numbers
- Environment indicators (development, staging, production)

```bash
# View all environment variables
env

# View a specific one
echo $PATH

# Set a variable for the current session
export MY_VAR="hello"

# Set a variable for a single command
PORT=4000 bun run start
```

**How Environment Variables Work**

When a process starts, it inherits environment variables from its parent process. This creates a chain from the shell to your application:

```
Shell (bash/zsh) → starts → Node/Bun process → reads → process.env
```

In JavaScript runtimes, `process.env` is an object containing all inherited environment variables:

```typescript
// Access environment variables
const port = process.env.PORT || 3000;
const dbUrl = process.env.DATABASE_URL;

// Check if in production
if (process.env.NODE_ENV === "production") {
  // Production-specific code
}
```

**The .env File Pattern**

[dotenv](https://www.npmjs.com/package/dotenv) is a popular package that loads variables from a `.env` file into `process.env`:

```typescript
import "dotenv/config";
// Now process.env contains values from .env file
```

Example `.env` file:
```
PORT=3000
DATABASE_URL=postgresql://localhost:5432/mydb
API_KEY=secret123
```

**Important:** Bun has built-in `.env` support. It automatically loads `.env` files without requiring dotenv.

### Teaching Points

- Environment variables exist at the OS level, not in your code
- `.env` files are a development convenience, not a Node.js feature
- **Never commit `.env` files to git** - use `.env.example` as a template
- Variables can be overridden at runtime: `PORT=5000 bun dev`
- Order of precedence: CLI override > shell export > .env file

### Task 1 Guidance

Students complete three sub-tasks to understand different ways to set environment variables:

1. **File-based configuration** (.env file)
2. **Runtime override** (`PORT=5000 bun dev`)
3. **Shell export** (`export PORT=5000 && bun dev`)

Common mistakes:
- Forgetting to restart the server after changing `.env`
- Typos in variable names (case-sensitive!)
- Not understanding that `.env` requires dotenv in Node.js (but not in Bun)

### DevOps Environments vs Environment Variables

Clarify the terminology confusion students often have:

| Term | Meaning |
|------|---------|
| **Environment variables** | Technical mechanism (`process.env`) |
| **DevOps environments** | Deployment stages (dev, staging, prod) |

Environment variables *enable* different DevOps environments by changing configuration per stage:

```bash
# Development environment
DATABASE_URL=localhost:5432/dev_db
LOG_LEVEL=debug

# Production environment
DATABASE_URL=prod-server:5432/prod_db
LOG_LEVEL=error
```

---

## Topic 2: Containers vs Virtual Machines

### The Problem Containers Solve

Before containers, deploying applications was painful:
- "Works on my machine" syndrome
- Different OS versions, library versions, configurations
- Heavy virtual machines for isolation
- Slow provisioning and scaling

Containers package an application with all its dependencies into a single, portable unit.

### Key Concepts

**Virtual Machines (VMs)**

VMs run a complete operating system on virtualized hardware:

```
┌─────────────────────────────────────────┐
│           Host Operating System          │
├─────────────────────────────────────────┤
│              Hypervisor                  │
├─────────┬─────────┬─────────┬───────────┤
│  VM 1   │  VM 2   │  VM 3   │   VM 4    │
│ Full OS │ Full OS │ Full OS │  Full OS  │
│  App    │  App    │  App    │   App     │
└─────────┴─────────┴─────────┴───────────┘
```

- Full OS per VM (1-20+ GB each)
- Heavy resource usage (GB of RAM each)
- Slow to start (minutes)
- Complete isolation (different kernels)
- Managed by hypervisors: [VMware](https://www.vmware.com/), [VirtualBox](https://www.virtualbox.org/), [Hyper-V](https://docs.microsoft.com/en-us/virtualization/hyper-v-on-windows/)

**Containers**

Containers share the host OS kernel but isolate processes:

```
┌─────────────────────────────────────────┐
│           Host Operating System          │
├─────────────────────────────────────────┤
│              Docker Engine               │
├─────────┬─────────┬─────────┬───────────┤
│Container│Container│Container│ Container │
│  App    │  App    │  App    │   App     │
└─────────┴─────────┴─────────┴───────────┘
```

- Share host OS kernel
- Lightweight (MB of storage, KB of RAM overhead)
- Fast to start (seconds or milliseconds)
- Process-level isolation (same kernel, isolated namespaces)
- Use Linux kernel features: [namespaces](https://man7.org/linux/man-pages/man7/namespaces.7.html), [cgroups](https://man7.org/linux/man-pages/man7/cgroups.7.html)

**Analogy**

| Virtual Machines | Containers |
|------------------|------------|
| Separate houses | Apartments in a building |
| Own foundation, plumbing, electrical | Shared building infrastructure |
| Complete independence | Efficient resource sharing |
| Higher overhead | Lower overhead |

### Docker on macOS and Windows

Docker containers require a Linux kernel. On non-Linux systems:

- **macOS**: Docker Desktop runs a lightweight [LinuxKit](https://github.com/linuxkit/linuxkit) VM
- **Windows**: Uses [WSL 2](https://docs.microsoft.com/en-us/windows/wsl/) (Windows Subsystem for Linux) or Hyper-V

This is why Docker Desktop uses more resources than on native Linux.

### Images vs Containers

| Image | Container |
|-------|-----------|
| Blueprint/template | Running instance |
| Read-only layers | Read-write layer on top |
| Stored on disk | Running in memory |
| Built with `docker build` | Created with `docker run` |
| Can exist without containers | Requires an image |

Think of it like classes and objects in programming: an image is the class definition, a container is an instance.

### Docker Terminology

**docker-compose vs docker compose**

- `docker-compose`: Old standalone tool (v1, Python-based)
- `docker compose`: Built into Docker CLI (v2, Go-based)

Both use the same YAML syntax. The hyphenated version is [deprecated](https://docs.docker.com/compose/migrate/) but still works.

**Docker Engine vs Docker Desktop**

| Docker Engine | Docker Desktop |
|---------------|----------------|
| Core runtime only | GUI + Engine + extras |
| CLI + daemon | Visual management |
| Linux only (native) | macOS, Windows, Linux |
| Free | Free for personal/small business |

---

## Topic 3: Dockerfile Basics

### What is a Dockerfile?

A [Dockerfile](https://docs.docker.com/reference/dockerfile/) is a text file containing instructions to build a Docker image. Each instruction creates a layer in the final image.

### Key Instructions

```dockerfile
# Base image - every Dockerfile starts with FROM
FROM oven/bun:1.3-alpine

# Set working directory for subsequent commands
WORKDIR /app

# Copy files from host to container
COPY package.json bun.lockb ./

# Execute command during build
RUN bun install

# Copy remaining files
COPY . .

# Document which port the app uses (metadata only)
EXPOSE 3000

# Default command when container starts
CMD ["bun", "start"]
```

### Instruction Details

**FROM** - [Documentation](https://docs.docker.com/reference/dockerfile/#from)

Every Dockerfile must start with FROM. It specifies the base image:

```dockerfile
# Official images from Docker Hub
FROM node:20-alpine
FROM oven/bun:1.3-alpine
FROM nginx:alpine
FROM postgres:15

# Specific version tags
FROM node:20.10.0-alpine3.18
```

Image naming convention: `name:tag`
- `alpine` variants are smaller (~5MB vs ~900MB for full images)
- `slim` variants are medium-sized
- `latest` is mutable and should be avoided in production

**WORKDIR** - [Documentation](https://docs.docker.com/reference/dockerfile/#workdir)

Sets the working directory for RUN, CMD, COPY, etc.:

```dockerfile
WORKDIR /app
# All subsequent commands run from /app
```

Creates the directory if it doesn't exist.

**COPY vs ADD** - [Documentation](https://docs.docker.com/reference/dockerfile/#copy)

```dockerfile
# COPY: Simple file copy (prefer this)
COPY package.json ./
COPY src/ ./src/

# ADD: Can extract archives and fetch URLs (avoid unless needed)
ADD archive.tar.gz /app/
ADD https://example.com/file.txt /app/
```

Use COPY unless you specifically need ADD's extra features.

**RUN** - [Documentation](https://docs.docker.com/reference/dockerfile/#run)

Executes commands during the build process:

```dockerfile
# Install dependencies
RUN bun install

# Multiple commands (creates one layer)
RUN apt-get update && apt-get install -y \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*
```

Each RUN creates a new layer. Combine related commands to reduce layers.

**CMD vs ENTRYPOINT** - [Documentation](https://docs.docker.com/reference/dockerfile/#cmd)

```dockerfile
# CMD: Default command, easily overridden
CMD ["bun", "start"]

# ENTRYPOINT: The executable, harder to override
ENTRYPOINT ["bun"]
CMD ["start"]  # Default arguments to ENTRYPOINT
```

| Aspect | CMD | ENTRYPOINT |
|--------|-----|------------|
| Override | `docker run myapp other-command` | `docker run --entrypoint other myapp` |
| Use case | Default behavior | Enforced executable |

**Exec form vs Shell form**

```dockerfile
# Exec form (preferred) - runs directly
CMD ["bun", "start"]

# Shell form - runs via /bin/sh -c
CMD bun start
```

Exec form is preferred because:
- Signals are passed correctly (important for graceful shutdown)
- No shell processing overhead
- More predictable behavior

**EXPOSE** - [Documentation](https://docs.docker.com/reference/dockerfile/#expose)

```dockerfile
EXPOSE 3000
EXPOSE 80/tcp
EXPOSE 53/udp
```

EXPOSE is **documentation only**. It does NOT publish ports. Use `-p` flag with `docker run` or `ports` in docker-compose.

### Layer Caching

Docker caches each layer. If a layer hasn't changed, Docker reuses it. This significantly speeds up builds.

```dockerfile
# Good: Dependencies cached unless package.json changes
COPY package.json bun.lockb ./
RUN bun install
COPY . .

# Bad: Any file change invalidates the cache
COPY . .
RUN bun install
```

Order instructions from least-frequently changed to most-frequently changed.

### Basic Docker Commands

**docker build** - [Documentation](https://docs.docker.com/reference/cli/docker/image/build/)

```bash
# Build image with tag
docker build -t myapp .

# Build with specific tag/version
docker build -t myapp:v1.0.0 .

# Build with different Dockerfile
docker build -t myapp -f Dockerfile.prod .

# Build with build arguments
docker build --build-arg NODE_ENV=production -t myapp .

# Build without cache
docker build --no-cache -t myapp .
```

The `.` specifies the build context (files available during build).

**docker run** - [Documentation](https://docs.docker.com/reference/cli/docker/container/run/)

```bash
# Basic run (foreground)
docker run myapp

# Run with port mapping (host:container)
docker run -p 3000:3000 myapp

# Run in detached mode (background)
docker run -d -p 3000:3000 myapp

# Run with environment variable
docker run -e PORT=4000 -e NODE_ENV=production myapp

# Run with a name
docker run --name my-container myapp

# Run and remove when stopped
docker run --rm myapp

# Run with interactive terminal
docker run -it myapp sh
```

**Container management**

```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# Stop a container
docker stop <container-id>

# Start a stopped container
docker start <container-id>

# Remove a container
docker rm <container-id>

# Stop and remove
docker rm -f <container-id>

# Remove all stopped containers
docker container prune
```

**Image management**

```bash
# List images
docker images

# Remove an image
docker rmi <image-name>

# Remove unused images
docker image prune

# Remove all unused images (including tagged)
docker image prune -a
```

**Logs and debugging**

```bash
# View container logs
docker logs <container-id>

# Follow logs in real-time
docker logs -f <container-id>

# Show last 100 lines
docker logs --tail 100 <container-id>

# Execute command in running container
docker exec -it <container-id> sh
```

---

## Topic 4: Docker Compose

### Why Docker Compose?

Docker Compose simplifies running multi-container applications. Compare these approaches:

**Without Compose:**
```bash
docker network create myapp
docker run -d --network myapp --name db postgres:15
docker run -d --network myapp -p 3000:3000 \
  -e DATABASE_URL=postgresql://db:5432/app \
  --name app myapp
```

**With Compose:**
```yaml
services:
  db:
    image: postgres:15
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - DATABASE_URL=postgresql://db:5432/app
```

Then simply: `docker compose up`

### docker-compose.yml Structure

```yaml
# Optional: Compose file version (v2+ syntax doesn't need this)
# version: "3.8"

services:
  # Service name (becomes hostname on the network)
  app:
    # Build from Dockerfile in current directory
    build: .

    # Or use an existing image
    # image: nginx:alpine

    # Port mapping (host:container)
    ports:
      - "3000:3000"

    # Environment variables
    environment:
      - NODE_ENV=production
      - DATABASE_URL=postgresql://db:5432/mydb

    # Or load from file
    env_file:
      - .env

    # Wait for other services
    depends_on:
      - db

    # Mount volumes
    volumes:
      - ./src:/app/src  # Bind mount
      - node_modules:/app/node_modules  # Named volume

  db:
    image: postgres:15-alpine
    environment:
      - POSTGRES_PASSWORD=secret
    volumes:
      - postgres_data:/var/lib/postgresql/data

# Define named volumes
volumes:
  node_modules:
  postgres_data:
```

### Key Commands

```bash
# Start services
docker compose up

# Start in detached mode (background)
docker compose up -d

# Start and rebuild images
docker compose up --build

# Stop services (keeps containers)
docker compose stop

# Stop and remove containers
docker compose down

# Stop, remove containers, and delete volumes
docker compose down -v

# View logs
docker compose logs

# Follow logs for specific service
docker compose logs -f app

# List running services
docker compose ps

# Execute command in service
docker compose exec app sh

# Scale a service
docker compose up -d --scale app=3
```

### Common docker-compose.yml Patterns

**Development with hot reload:**
```yaml
services:
  app:
    build: .
    volumes:
      - ./src:/app/src  # Mount source for hot reload
    ports:
      - "3000:3000"
```

**Database with persistence:**
```yaml
services:
  db:
    image: postgres:15-alpine
    volumes:
      - postgres_data:/var/lib/postgresql/data
    environment:
      - POSTGRES_PASSWORD=secret

volumes:
  postgres_data:
```

**Multiple environments:**
```yaml
# docker-compose.yml (base)
services:
  app:
    build: .

# docker-compose.override.yml (dev, auto-loaded)
services:
  app:
    volumes:
      - ./src:/app/src
    ports:
      - "3000:3000"

# docker-compose.prod.yml
services:
  app:
    image: myapp:latest
    restart: always
```

Run with: `docker compose -f docker-compose.yml -f docker-compose.prod.yml up`

### Task 4 Notes

The provided Dockerfile has intentional issues for students to debug:

1. Old Node version (should use Bun)
2. Missing WORKDIR
3. COPY before dependency install (bad caching)
4. Wrong port in EXPOSE
5. Trying to run TypeScript directly with node

---

## Common Student Questions

**Q: Why is my container immediately stopping?**
A: The main process likely exited. Check logs with `docker logs`. Common causes:
- Application error on startup
- Missing environment variables
- Wrong CMD (command not found)

**Q: How do I access the container's filesystem?**
A: Use `docker exec -it <container> sh` to get a shell inside the running container.

**Q: Why aren't my code changes reflected?**
A: You need to rebuild: `docker compose up --build`. For development, use volume mounts for hot reload.

**Q: What's the difference between EXPOSE and publishing ports?**
A: EXPOSE is documentation. To actually publish ports, use `-p` flag or `ports` in docker-compose.

---

## Resources

- [Docker Overview](https://docs.docker.com/get-started/docker-overview/)
- [Dockerfile Reference](https://docs.docker.com/reference/dockerfile/)
- [Docker Compose Reference](https://docs.docker.com/compose/compose-file/)
- [Docker CLI Reference](https://docs.docker.com/reference/cli/docker/)
- [Best Practices for Dockerfiles](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- [Docker Hub](https://hub.docker.com/) - Official image registry
