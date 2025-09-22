# Docker Compose Task - Simplify Container Management

## Objective
Learn how to use Docker Compose instead of complex `docker run` commands, and fix common Dockerfile issues.

## Background
You have the same Express server from the previous task, but:
1. The Dockerfile has several issues that prevent it from working correctly
2. You need to create a `docker-compose.yml` file to manage the container

## What You'll Learn
- **Docker Compose basics**: services, ports, environment variables, volumes
- **Debugging Dockerfile issues**
- **The difference between `docker run` and `docker-compose`**
- **YAML syntax for Docker Compose**
- **Managing environment variables in compose files**

## Project Structure
```
docker-compose/
├── src/
│   └── index.ts        # Express server
├── package.json        # Dependencies
├── tsconfig.json       # TypeScript config
├── Dockerfile          # HAS ERRORS - YOU NEED TO FIX
└── docker-compose.yml  # YOU WILL CREATE THIS
```

## Your Task

### Step 1: Analyze the Broken Dockerfile
The provided Dockerfile has several issues. Try to build it:
```bash
docker build -t broken-app .
```

You'll encounter errors. Your first task is to identify and fix some issues check out the hints to see specifics.
- Node version compatibility
- Missing working directory
- Build order problems
- TypeScript compilation missing
- Wrong port exposed
- Incorrect start command

### Step 2: Create docker-compose.yml
Instead of using long `docker run` commands, create a `docker-compose.yml` file that:

1. Defines a service called `app`
2. Builds from the current directory
3. Maps port 3000
4. Sets environment variables:
   - `NODE_ENV=production`
   - `APP_NAME=Compose Express App`
5. Optionally adds a restart policy

### Step 3: Run with Docker Compose

## Hints

### For Dockerfile fixes:
- Node 14 is outdated and may not support the TypeScript/package versions
- Always set a WORKDIR to avoid files in root
- Copy package*.json first, then npm install, then copy source for better caching
- TypeScript needs to be compiled before running
- The app runs on port 3000, not 8080
- You can't run .ts files directly with node

### For docker-compose.yml:
- Start with `version: '3.8'`
- Services go under a `services:` key
- Each service needs a name (like `app:`)
- Use `build: .` to build from current directory
- Port mapping syntax: `"HOST:CONTAINER"`
- Environment variables can be a list or dictionary

## Key Concepts to Remember
- **docker run vs docker-compose**: Compose manages complex configurations in a file
- **Dockerfile vs docker-compose.yml**: Dockerfile builds the image, compose orchestrates containers
- **Service**: A container definition in docker-compose
- **Build context**: The directory Docker uses to build the image (usually `.`)

## Success Criteria
You've completed this task when:
- [ ] The Dockerfile builds successfully
- [ ] You've created a working docker-compose.yml
- [ ] You can run `docker-compose up` without errors
- [ ] The server responds at http://localhost:3000
- [ ] You understand why docker-compose is useful for complex setups

## Example docker-compose.yml Structure
```yaml
version: '3.8'
services:
  service_name:
    build: 
      context: .
      dockerfile: Dockerfile
    ports:
      - "host_port:container_port"
    environment:
      - ENV_VAR=value
    restart: unless-stopped
```

## Challenge (Optional)
1. Add a health check to your docker-compose.yml
2. Use a `.env` file for environment variables
3. Add volume mapping for development (so code changes reflect without rebuild)

## Useful Commands
```bash
# Start services
docker-compose up

# Start in background
docker-compose up -d

# Stop services
docker-compose down

# View logs
docker-compose logs -f [service_name]

# Rebuild images
docker-compose up --build

# List running compose services
docker-compose ps

# Execute command in running container
docker-compose exec app sh
```

## Questions to Consider
- What advantages does docker-compose provide over docker run?
- When would you use docker-compose even for a single container?
- How are environment variables handled differently in Dockerfile vs docker-compose.yml?
