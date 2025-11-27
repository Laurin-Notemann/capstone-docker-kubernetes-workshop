# Docker Compose Task - Simplify Container Management

## Goal

Learn how to use Docker Compose instead of complex `docker run` commands, and fix common Dockerfile issues.

## Your Task

1.  The provided Dockerfile has issues, try to build it: `docker build -t broken-app .`
    Identify and fix some issues and apply your new knowledge of caching layers during the `COPY` steps, and working directories.

2.  Create a docker-compose.yml, instead of using long `docker run` commands, create a `docker-compose.yml` file that:

    1. Defines a service called `app`
    2. Builds from the current directory
    3. Maps port 3000
    4. Sets environment variables:
       - `NODE_ENV=production`
       - `APP_NAME=Compose Express App`

3.  Run with Docker Compose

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
