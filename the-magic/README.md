# The Magic Task - Multi-Container Application with Docker Compose

## Objective
Create a complete containerized application with Express and PostgreSQL using Docker Compose, understanding how containers communicate and manage data.

## Background
You have an Express application that needs a PostgreSQL database. Your task is to:
1. Create a Dockerfile for the Express app
2. Create a docker-compose.yml that runs both the app and PostgreSQL
3. Understand container networking and environment variables
4. Learn about data persistence with volumes

## What You'll Learn
- **Multi-container applications** with Docker Compose
- **Container networking** - how containers talk to each other
- **Environment variables** - different ways to set and use them
- **Volumes** - persisting database data
- **Production vs Development** environments
- **The complete container lifecycle**

## Project Structure
```
the-magic/
├── src/
│   └── index.ts         # Express + PostgreSQL app
├── package.json         # Dependencies
├── tsconfig.json        # TypeScript config
├── .env.example         # Example environment variables
├── Dockerfile           # YOU WILL CREATE THIS
└── docker-compose.yml   # YOU WILL CREATE THIS
```

## Your Task

### Step 1: Create the Dockerfile
Create a production-ready Dockerfile that:
1. Uses an appropriate Node.js base image
2. Sets up the working directory
3. Installs dependencies efficiently
4. Builds the TypeScript code
5. Runs with a non-root user (security best practice)
6. Only includes necessary files in the final image

### Step 2: Create docker-compose.yml
Create a `docker-compose.yml` that includes:

1. **App Service**:
   - Builds from your Dockerfile
   - Depends on the database
   - Sets environment variables
   - Maps port 3000

2. **Database Service**:
   - Uses postgres:15-alpine image
   - Sets POSTGRES_PASSWORD, POSTGRES_USER, POSTGRES_DB
   - Uses a volume for data persistence
   - Exposes port 5432 (optional for debugging)

3. **Network**:
   - Both services should be on the same network

### Step 3: Environment Variables
Set up proper environment variables:
- `DATABASE_URL` - connection string for PostgreSQL
- `NODE_ENV` - production/development
- `PORT` - port for the Express server

### Step 4: Test Your Setup
```bash
# Start everything
docker-compose up -d

# Initialize the database
curl -X POST http://localhost:3000/init

# Check health
curl http://localhost:3000/health

# Record a visit
curl -X POST http://localhost:3000/visits \
  -H "Content-Type: application/json" \
  -d '{"name": "Docker Student"}'

# Get visits
curl http://localhost:3000/visits
```

## Important Concepts

### Environment Variables
```bash
# Shell environment variable (temporary)
export DATABASE_URL='postgresql://...'

# Docker run
docker run -e DATABASE_URL='postgresql://...' myapp

# Docker Compose (in yaml)
environment:
  - DATABASE_URL=postgresql://...

# .env file (docker-compose automatically loads)
DATABASE_URL=postgresql://...
```

### Container Networking
- Containers in the same docker-compose network can reach each other by service name
- `db:5432` inside the network becomes `localhost:5432` outside

### Production Deployment
- "Push to production" means deploying to a live environment serving real users
- Production typically has:
  - Different environment variables
  - Stricter security settings
  - Performance optimizations
  - Monitoring and logging

## Key Concepts from the Quiz

1. **Environment Variables**:
   - `export VAR=value` creates a shell variable
   - Variables are lost when the shell closes
   - `.bashrc/.zshrc` runs commands when a new shell starts

2. **Containers vs VMs**:
   - Containers share the host OS kernel
   - VMs include a full guest OS
   - Containers are lighter and faster to start

3. **Docker Desktop vs Docker**:
   - Docker Desktop bundles Docker Engine, CLI, and GUI for macOS/Windows
   - Docker Engine is the core runtime

4. **Images vs Containers**:
   - Image = read-only template
   - Container = running instance of an image

## 🏁 Success Criteria
You've completed this task when:
- [ ] Both services start with `docker-compose up`
- [ ] The app can connect to the database
- [ ] `/health` endpoint shows database is connected
- [ ] You can create and retrieve visits
- [ ] Data persists even after `docker-compose down`
- [ ] You understand how the services communicate

## Example Structure

### Minimal docker-compose.yml structure:
```yaml
version: '3.8'
services:
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - DATABASE_URL=postgresql://user:pass@db:5432/dbname
    depends_on:
      - db
  
  db:
    image: postgres:15-alpine
    environment:
      - POSTGRES_USER=user
      - POSTGRES_PASSWORD=pass
      - POSTGRES_DB=dbname
    volumes:
      - postgres_data:/var/lib/postgresql/data

volumes:
  postgres_data:
```

## Challenges (Optional)
1. Add a pgAdmin service for database management
2. Implement health checks for both services
3. Use Docker secrets instead of environment variables for passwords
4. Add an nginx reverse proxy in front of the app
5. Set up different configs for dev/prod environments

## Useful Commands
```bash
# Start services in background
docker-compose up -d

# View logs
docker-compose logs -f [service_name]

# Execute commands in running container
docker-compose exec app sh
docker-compose exec db psql -U postgres

# Stop and remove containers (keeps volumes)
docker-compose down

# Stop and remove everything including volumes
docker-compose down -v

# Rebuild images
docker-compose build

# Scale a service
docker-compose up -d --scale app=3
```

## Questions to Ponder
- Why use volumes for database data?
- How do containers find each other by name?
- What happens to environment variables in a multi-stage Dockerfile?
- When would you use `docker-compose` in production?
- How would you handle secrets in a real production environment?

## Terminal Command Challenges
Try these commands:
```bash
# Print "Hello World"
echo "Hello World"

# Navigate to Desktop from home
cd ~/Desktop

# Check if our database container has the POSTGRES_USER environment variable
docker-compose exec db env | grep POSTGRES_USER
```
