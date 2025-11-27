# Docker Intermediate - Instructor Guide

## Workshop Overview

This workshop builds on Docker fundamentals and introduces multi-stage builds, complex compose configurations, and local development patterns. Students should have completed Docker Beginner.

---

## Topic 1: Multi-Stage Dockerfiles

### The Problem

Single-stage Dockerfiles often result in:
- **Large images**: Build tools, compilers, dev dependencies included
- **Security risks**: More packages = more potential vulnerabilities
- **Slow deployments**: Larger images take longer to pull

Example of a bloated image:
```dockerfile
FROM node:20
WORKDIR /app
COPY . .
RUN npm install
RUN npm run build
CMD ["node", "dist/index.js"]
# Result: 1GB+ image with TypeScript, dev dependencies, source code
```

### The Solution: Multi-Stage Builds

[Multi-stage builds](https://docs.docker.com/build/building/multi-stage/) allow multiple FROM statements. Each FROM starts a new build stage, and you can selectively copy artifacts between stages.

```dockerfile
# Stage 1: Build
FROM oven/bun:1.3-alpine AS builder
WORKDIR /app
COPY package.json bun.lockb ./
RUN bun install
COPY . .
RUN bun run build

# Stage 2: Production
FROM oven/bun:1.3-alpine
WORKDIR /app
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
CMD ["bun", "dist/index.js"]
# Result: ~150MB image with only production artifacts
```

### Key Concepts

**Build vs Runtime Dependencies**

| Build Time | Runtime |
|------------|---------|
| TypeScript compiler | Compiled JavaScript |
| Dev dependencies | Production dependencies only |
| Source maps | Application code |
| Build tools (webpack, vite) | Minimal runtime |
| Test frameworks | - |

**Stage Naming and References**

```dockerfile
# Named stage
FROM oven/bun:1.3-alpine AS builder

# Reference by name
COPY --from=builder /app/dist ./dist

# Reference by index (0-based)
COPY --from=0 /app/dist ./dist

# Reference external image
COPY --from=nginx:alpine /etc/nginx/nginx.conf /etc/nginx/
```

**Targeting Specific Stages**

Build only up to a specific stage:

```bash
# Build only the 'builder' stage
docker build --target builder -t myapp:dev .

# Useful for:
# - Debugging build issues
# - Creating dev vs prod images
# - CI/CD pipelines (test stage, build stage, deploy stage)
```

### Layer Caching Deep Dive

Docker caches each layer. When a layer changes, all subsequent layers are rebuilt.

```dockerfile
# Optimal ordering (least to most frequently changed)
FROM oven/bun:1.3-alpine
WORKDIR /app

# 1. System dependencies (rarely change)
RUN apk add --no-cache curl

# 2. Package files (change when dependencies update)
COPY package.json bun.lockb ./
RUN bun install

# 3. Source code (changes frequently)
COPY . .
RUN bun run build
```

**Cache busting**

```bash
# Force rebuild without cache
docker build --no-cache -t myapp .

# Rebuild from specific layer
# Change the ARG value to invalidate cache from that point
ARG CACHE_BUST=1
RUN echo "Cache bust: $CACHE_BUST" && bun run build
```

### Build Args vs Environment Variables

| Aspect | ARG | ENV |
|--------|-----|-----|
| Available during | Build only | Build and runtime |
| Set via | `--build-arg` | `-e` or `environment:` |
| Use case | Build-time config | Runtime config |
| In final image | No | Yes |

```dockerfile
# Build argument with default
ARG NODE_ENV=production

# Convert to environment variable
ENV NODE_ENV=$NODE_ENV

# Use in RUN commands
RUN echo "Building for: $NODE_ENV"
```

**Common build args:**

```bash
docker build \
  --build-arg NODE_ENV=production \
  --build-arg VITE_API_URL=https://api.example.com \
  --build-arg BUILD_DATE=$(date -u +"%Y-%m-%dT%H:%M:%SZ") \
  -t myapp .
```

### Debugging Builds

**Verbose output:**

```bash
# Show all build output
docker build --progress=plain -t myapp .

# Even more verbose
DOCKER_BUILDKIT=0 docker build -t myapp .
```

**Interactive debugging:**

```bash
# Build up to a specific stage
docker build --target builder -t myapp:debug .

# Run shell in that stage
docker run -it myapp:debug sh
```

**BuildKit features:**

[BuildKit](https://docs.docker.com/build/buildkit/) is Docker's modern build system with improved caching and features.

```dockerfile
# Cache mounts (faster builds)
RUN --mount=type=cache,target=/root/.bun/install/cache bun install

# Secret mounts (build-time secrets)
RUN --mount=type=secret,id=npm_token \
    NPM_TOKEN=$(cat /run/secrets/npm_token) npm install
```

### Task 1: Backend Dockerfile

Students create a production-ready Dockerfile for a TypeScript backend.

**Common mistakes:**
- Forgetting to copy package.json first (breaks caching)
- Including node_modules in the image (should be built fresh)
- Missing WORKDIR in production stage
- Not pruning dev dependencies

**Solution pattern:**
```dockerfile
FROM oven/bun:1.3-alpine AS builder
WORKDIR /app
COPY package.json bun.lockb ./
RUN bun install
COPY . .
RUN bun run build

FROM oven/bun:1.3-alpine
WORKDIR /app
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/package.json ./
RUN bun install --production
EXPOSE 3000
CMD ["bun", "dist/index.js"]
```

### Task 2: Frontend Dockerfile

Students build a static frontend with build args for API URL.

**Why nginx for frontends?**

Frontend applications (React, Vue, Vite) compile to static files (HTML, CSS, JS). These need a web server to serve them to browsers.

| Option | Image Size | Use Case |
|--------|------------|----------|
| [nginx](https://hub.docker.com/_/nginx) | ~25MB (alpine) | Production static serving |
| [Node/Bun](https://hub.docker.com/r/oven/bun) | ~150MB+ | When you need SSR |
| [Apache](https://hub.docker.com/_/httpd) | ~60MB | Legacy compatibility |

**Why build args for API URL?**

Single-page applications (SPAs) embed configuration at build time. The API URL becomes part of the compiled JavaScript:

```typescript
// This gets replaced at build time with the actual value
const API_URL = import.meta.env.VITE_API_URL;
```

```dockerfile
# Build stage
FROM oven/bun:1.3-alpine AS builder
WORKDIR /app
COPY package.json bun.lockb ./
RUN bun install
COPY . .

# Build arg becomes environment variable for Vite
ARG VITE_API_URL=http://localhost:3000
ENV VITE_API_URL=$VITE_API_URL
RUN bun run build

# Production stage
FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

**nginx configuration:**

For SPAs with client-side routing, you need to handle 404s:

```nginx
# nginx.conf or in /etc/nginx/conf.d/default.conf
server {
    listen 80;
    root /usr/share/nginx/html;
    index index.html;

    # Handle client-side routing
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Cache static assets
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

---

## Topic 2: Complex Docker Compose

### Service Dependencies

Simple dependency (wait for container to start):

```yaml
services:
  backend:
    depends_on:
      - db
```

**Problem:** The container starting doesn't mean the service is ready. PostgreSQL takes time to initialize.

**Solution:** Health check conditions:

```yaml
services:
  db:
    image: postgres:15-alpine
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 5s
      timeout: 5s
      retries: 5

  backend:
    depends_on:
      db:
        condition: service_healthy
```

**Health check options:**

| Option | Description | Default |
|--------|-------------|---------|
| test | Command to run | Required |
| interval | Time between checks | 30s |
| timeout | Max time for check | 30s |
| retries | Failures before unhealthy | 3 |
| start_period | Startup grace period | 0s |

### Volumes Deep Dive

**Named Volumes** - Managed by Docker, persistent:

```yaml
services:
  db:
    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:  # Docker manages this
```

```bash
# List volumes
docker volume ls

# Inspect volume
docker volume inspect postgres_data

# Remove unused volumes
docker volume prune
```

**Bind Mounts** - Direct host filesystem access:

```yaml
services:
  app:
    volumes:
      - ./src:/app/src        # Source code
      - ./config:/app/config  # Config files
```

**Anonymous Volumes** - Prevent overwrites:

```yaml
services:
  app:
    volumes:
      - ./src:/app/src
      - /app/node_modules  # Anonymous volume protects this
```

This is important because when you mount `./src:/app/src`, the host directory overwrites the container's `/app` directory. An anonymous volume for `/app/node_modules` preserves the container's installed dependencies.

**Volume comparison:**

| Type | Syntax | Managed By | Use Case |
|------|--------|------------|----------|
| Named | `volume_name:/path` | Docker | Database persistence |
| Bind mount | `./host:/container` | You | Development, config |
| Anonymous | `/container/path` | Docker | Protect directories |
| tmpfs | `tmpfs:/path` | Memory | Sensitive data |

### Networks

Docker Compose creates a default network for all services. Services can reach each other by service name.

```yaml
services:
  backend:
    environment:
      # 'db' is the hostname
      - DATABASE_URL=postgresql://postgres:secret@db:5432/myapp
  db:
    image: postgres:15-alpine
```

**Custom networks:**

```yaml
services:
  frontend:
    networks:
      - frontend-network

  backend:
    networks:
      - frontend-network
      - backend-network

  db:
    networks:
      - backend-network  # Not accessible from frontend

networks:
  frontend-network:
  backend-network:
```

**External networks** (for communication between compose projects):

```yaml
networks:
  traefik-public:
    external: true  # Created outside this compose file
```

### Build Configuration

```yaml
services:
  app:
    build:
      context: .
      dockerfile: Dockerfile.prod
      args:
        NODE_ENV: production
        VITE_API_URL: https://api.example.com
      target: production  # Multi-stage target
      cache_from:
        - myapp:latest
```

### Restart Policies

```yaml
services:
  app:
    restart: unless-stopped  # Recommended for production
```

| Policy | Behavior |
|--------|----------|
| `no` | Never restart (default) |
| `always` | Always restart |
| `on-failure` | Restart on non-zero exit |
| `unless-stopped` | Restart unless manually stopped |

---

## Topic 3: Local Development Patterns

### When to Use Docker for Development

**Use Docker for:**

| Service | Why |
|---------|-----|
| Databases | Consistent versions, easy reset |
| Redis/Memcached | No local installation |
| Message queues | RabbitMQ, Kafka |
| Mail servers | Mailhog, Mailpit |

**Avoid Docker for:**

| Service | Why |
|---------|-----|
| Frontend dev | Hot reload issues, volume sync overhead |
| Active backend dev | Faster to run natively |
| Debugging | Easier without container layer |

### Hybrid Development Setup

Run infrastructure in Docker, application natively:

```yaml
# docker-compose.yml
services:
  db:
    image: postgres:15-alpine
    ports:
      - "5432:5432"  # Exposed to host
    environment:
      - POSTGRES_PASSWORD=secret
      - POSTGRES_DB=myapp
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:alpine
    ports:
      - "6379:6379"

volumes:
  postgres_data:
```

```bash
# Terminal 1: Start infrastructure
docker compose up -d

# Terminal 2: Run backend natively
DATABASE_URL=postgresql://postgres:secret@localhost:5432/myapp bun dev
```

### Environment Variable Patterns

**Development vs Docker:**

```bash
# .env.local (native development)
DATABASE_URL=postgresql://localhost:5432/myapp
REDIS_URL=redis://localhost:6379

# .env.docker (running in Docker)
DATABASE_URL=postgresql://db:5432/myapp
REDIS_URL=redis://redis:6379
```

**Loading different env files:**

```yaml
services:
  app:
    env_file:
      - .env.docker
```

### Makefile for Common Tasks

Create a `Makefile` for common operations:

```makefile
.PHONY: dev up down logs clean

dev:
	docker compose up -d db redis
	bun dev

up:
	docker compose up --build

down:
	docker compose down

logs:
	docker compose logs -f

clean:
	docker compose down -v
	docker image prune -f
```

---

## Task 3: The Magic

Full-stack application combining everything:
- Frontend (Vite + nginx)
- Backend (Express + PostgreSQL)
- Database (PostgreSQL)

### Key Concepts to Understand

**1. Service Networking**

```
Browser → localhost:8080 → Frontend (nginx)
Browser → localhost:3000 → Backend (Express)
Backend → db:5432 → PostgreSQL (internal network)
```

The frontend makes requests to `http://localhost:3000` because the browser makes the request, not the container.

**2. Build Args for Frontend**

```yaml
frontend:
  build:
    context: ./frontend
    args:
      VITE_API_URL: http://localhost:3000
```

This URL is from the browser's perspective, not the container's.

**3. Health Check Dependencies**

```yaml
backend:
  depends_on:
    db:
      condition: service_healthy
```

Without this, the backend might try to connect before PostgreSQL is ready.

**4. Volume Persistence**

```yaml
volumes:
  postgres_data:
```

Data survives `docker compose down`. Use `docker compose down -v` to reset.

### Common Issues

| Issue | Cause | Solution |
|-------|-------|----------|
| Backend can't connect to DB | DB not ready | Add health check condition |
| Frontend can't reach backend | Wrong API URL | Use `localhost`, not `backend` |
| Data lost on restart | No volume | Add named volume |
| Port already in use | Previous container | `docker compose down` first |

### Debugging Tips

```bash
# Check service status
docker compose ps

# View all logs
docker compose logs

# Follow specific service
docker compose logs -f backend

# Shell into container
docker compose exec backend sh

# Connect to database
docker compose exec db psql -U postgres
```

Let students struggle before helping - the debugging process teaches more than the solution.

---

## Common Student Questions

**Q: Why is my frontend showing a CORS error?**
A: The backend needs to allow requests from the frontend origin. Make sure CORS is configured:
```typescript
import cors from "cors";
app.use(cors({ origin: "http://localhost:8080" }));
```

**Q: Why aren't my database changes persisting?**
A: Check if you're using a named volume. Anonymous volumes or no volumes mean data is lost when the container stops.

**Q: How do I reset the database?**
A: Remove the volume: `docker compose down -v` then `docker compose up`.

**Q: Why is the build so slow?**
A: Check your `.dockerignore` file. Make sure `node_modules` is excluded to prevent copying unnecessary files.

---

## Resources

- [Multi-stage Builds](https://docs.docker.com/build/building/multi-stage/)
- [Docker Compose Specification](https://docs.docker.com/compose/compose-file/)
- [Dockerfile Best Practices](https://docs.docker.com/develop/develop-images/dockerfile_best-practices/)
- [BuildKit Documentation](https://docs.docker.com/build/buildkit/)
- [nginx Docker Hub](https://hub.docker.com/_/nginx)
- [PostgreSQL Docker Hub](https://hub.docker.com/_/postgres)
