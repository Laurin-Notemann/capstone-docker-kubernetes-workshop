# Docker Intermediate - Instructor Guide

## Workshop Overview

This workshop builds on Docker fundamentals and introduces multi-stage builds, complex compose configurations, and local development patterns. Students should have completed Docker Beginner.

## Topic 1: Multi-Stage Dockerfiles

### Key Concepts

Multi-stage builds solve two problems:

1. Large image sizes from build dependencies
2. Security risks from including build tools in production

**Build vs Runtime Dependencies**

Explain the difference:

- Build: TypeScript compiler, dev dependencies, source maps
- Runtime: Only compiled JS, production dependencies

**Stage Syntax**

```dockerfile
# Build stage
FROM oven/bun:1.3-alpine AS builder
WORKDIR /app
COPY package.json bun.lockb ./
RUN bun install
COPY . .
RUN bun run build

# Production stage
FROM oven/bun:1.3-alpine
WORKDIR /app
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules
CMD ["bun", "dist/index.js"]
```

**Layer Caching**

Critical optimization: Copy package files before source code.

```dockerfile
# Good - cache dependencies
COPY package.json bun.lockb ./
RUN bun install
COPY . .

# Bad - invalidates cache on any file change
COPY . .
RUN bun install
```

### Build Args vs Environment Variables

Build args: Available only during build (API keys for private packages, build-time configuration)
Env vars: Available at runtime (database URLs, feature flags)

```dockerfile
ARG NODE_ENV=production
ENV NODE_ENV=$NODE_ENV
```

### Debugging Builds

Use --progress=plain to see full output:

```bash
docker build --progress=plain -t myapp .
```

### Entrypoint vs CMD

- ENTRYPOINT: The executable, harder to override
- CMD: Default arguments, easy to override

```dockerfile
ENTRYPOINT ["bun"]
CMD ["dist/index.js"]

# Can run with: docker run myapp dist/other.js
```

### Task 1

Students create a production-ready Dockerfile for a TypeScript backend.

Common issues:

- Forgetting to copy package.json first
- Not using --production flag for npm
- Missing WORKDIR in production stage

### Task 2

Students build a static frontend with build args for API URL.

Key learning: Build-time vs runtime configuration for SPAs.

The API URL must be set at build time because it gets bundled into the JavaScript.

**Why nginx for frontends?**

Frontend applications (React, Vue, Vite, etc.) compile to static files (HTML, CSS, JS). Unlike a backend server that runs continuously and handles requests, these are just files that need to be served to browsers.

Options for serving static files:

1. **nginx** (recommended): Lightweight, fast, production-ready web server designed for serving static content. The alpine variant is only ~5MB.
2. **Node/Bun server**: Overkill for static files, larger image, unnecessary runtime overhead.
3. **Apache**: Heavier than nginx, more configuration complexity.

Multi-stage pattern for frontends:

```dockerfile
# Stage 1: Build the application
FROM oven/bun:1.3-alpine AS builder
WORKDIR /app
COPY package.json bun.lockb ./
RUN bun install
COPY . .
ARG VITE_API_URL=http://localhost:3000
ENV VITE_API_URL=$VITE_API_URL
RUN bun run build

# Stage 2: Serve with nginx
FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

Key points:
- Build stage has all the tooling (Bun, dependencies)
- Production stage only has nginx and the built files
- Final image is ~25MB instead of ~200MB+
- nginx serves from `/usr/share/nginx/html` by default

## Topic 2: Complex Docker Compose

### Service Dependencies

```yaml
services:
  backend:
    depends_on:
      db:
        condition: service_healthy
```

### Volumes

Two types:

1. Named volumes: Persistent data (databases)
2. Bind mounts: Development (hot reload)

```yaml
volumes:
  postgres_data: # Named volume

services:
  db:
    volumes:
      - postgres_data:/var/lib/postgresql/data
  backend:
    volumes:
      - ./src:/app/src # Bind mount for dev
```

### Networks

Services on the same network can reach each other by service name:

```yaml
services:
  backend:
    environment:
      - DATABASE_URL=postgresql://postgres:password@db:5432/myapp
  db:
    # 'db' is the hostname within the network
```

## Topic 3: Local Development Patterns

### When to Use Docker for Development

Use Docker:

- Database, Redis, other services
- Backend if you do not want to install runtime (Java, Go, etc.)
- Consistent environment across team

Avoid Docker:

- Frontend development (hot reload issues)
- Active backend development (volume sync overhead)

### Typical Setup

```yaml
services:
  db:
    image: postgres:15-alpine
  redis:
    image: redis:alpine
  # Backend runs locally with: bun dev
```

Environment variables make switching easy:

```bash
# Local development
DATABASE_URL=postgresql://localhost:5432/myapp

# Docker network
DATABASE_URL=postgresql://db:5432/myapp
```

### Task 3: The Magic

Full-stack application: frontend (Vite + nginx), backend (Express), PostgreSQL.

This task combines everything learned:
- Multi-stage Dockerfile for backend
- Multi-stage Dockerfile for frontend with build args
- Docker Compose with multiple services
- Volume persistence for database
- Service health checks and dependencies

Key learning points:
- Service naming for internal networking (`db` hostname)
- Build args for frontend API URL (browser vs container network)
- Health check conditions for startup order
- Named volumes for database persistence

Let students struggle before helping - the debugging process is valuable.

## Resources

- Docker multi-stage builds: https://docs.docker.com/build/building/multi-stage/
- Docker Compose specification: https://docs.docker.com/compose/compose-file/
- Best practices: https://docs.docker.com/develop/develop-images/dockerfile_best-practices/
