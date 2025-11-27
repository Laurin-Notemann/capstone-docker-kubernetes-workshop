# Dockerfiles Task - Build Your First Container

## Goal

Learn how to create a Dockerfile from scratch to containerize a TypeScript Express application.

## Prepare task

```bash
bun install
```

```bash
bun dev
```

## Your Task

1.  Create a Dockerfile
    Create a file named `Dockerfile` (no extension) in this directory with the following requirements:

    1. Start from Bun base image (hint: `oven/bun:1.3-alpine` is a good choice)
    2. Copy the files
    3. Set the command to run the server

2.  Build Your Image with `docker build`

3.  Run your image with `docker run`

4.  Then test it by visiting http://localhost:3000

5.  Research how to update the Environment variable when running the `docker run` command

## Useful Commands

```bash
# Build an image
docker build -t IMAGE_NAME .

# List images
docker images

# Run a container
docker run -p HOST_PORT:CONTAINER_PORT IMAGE_NAME

# List running containers
docker ps

# Stop a container
docker stop CONTAINER_ID

# Remove an image
docker rmi IMAGE_NAME
```
