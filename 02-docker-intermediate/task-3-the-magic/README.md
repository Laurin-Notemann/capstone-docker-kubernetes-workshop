# Task 3: The Magic

## Setup

Test the backend locally:

```bash
cd backend
bun install
bun dev
```

Test the frontend locally:

```bash
cd frontend
bun install
bun dev
```

## Task

Create a complete containerized full-stack application with Docker Compose:
- Frontend (Vite) served by nginx
- Backend (Express + PostgreSQL)
- Database (PostgreSQL)

### 1. Create Backend Dockerfile

In `backend/Dockerfile`:
- Use multi-stage build with `oven/bun:1.3-alpine`
- Install dependencies efficiently (cache layers)
- Only include necessary files in final image

### 2. Create Frontend Dockerfile

In `frontend/Dockerfile`:
- Build stage with `oven/bun:1.3-alpine`
- Accept build arg `VITE_API_URL`
- Production stage with `nginx:alpine`

### 3. Create docker-compose.yml

Define these services:

**db** (PostgreSQL)
- Image: `postgres:15-alpine`
- Environment: POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB
- Volume for data persistence
- Health check

**backend**
- Build from `./backend`
- Depends on db (with health check condition)
- Environment: DATABASE_URL, NODE_ENV, PORT
- Port: 3000

**frontend**
- Build from `./frontend` with build arg VITE_API_URL
- Depends on backend
- Port: 8080

### Requirements

- All services on the same network
- Database data persisted in a named volume
- Backend waits for database to be healthy
- Frontend built with `VITE_API_URL=http://localhost:3000`

## Verification

```bash
docker compose up --build
```

1. Frontend: http://localhost:8080
2. Backend: http://localhost:3000
3. Click "Check Health" to verify backend connection
4. Click "Initialize Database" to create the visits table
5. Record some visits and load them

## Tips

- Services reach each other by service name: `db`, `backend`
- Frontend VITE_API_URL is `http://localhost:3000` (browser makes the request)
- Backend DATABASE_URL is `postgresql://user:pass@db:5432/dbname` (internal network)
- Use `depends_on` with `condition: service_healthy`

## Useful Commands

```bash
# Start everything
docker compose up --build

# Start in background
docker compose up -d --build

# Stop and remove
docker compose down

# Stop and remove including volumes
docker compose down -v

# View logs
docker compose logs -f backend

# Execute command in container
docker compose exec backend sh
docker compose exec db psql -U postgres
```
