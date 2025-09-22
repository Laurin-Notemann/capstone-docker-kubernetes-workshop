# Dockerfiles Task - Build Your First Container

## Objective
Learn how to create a Dockerfile from scratch to containerize a TypeScript Express application.

## Background
You have a simple Express server written in TypeScript. Your task is to:
1. Create a Dockerfile that builds and runs this application
2. Build the Docker image
3. Run the container

## 🔍 What You'll Learn
- **Dockerfile basics**: FROM, WORKDIR, COPY, RUN, EXPOSE, CMD
- **Multi-stage builds** (optional advanced task)
- **Environment variables** in containers
- **Building images vs running containers**
- **Port mapping**

## Project Structure
```
dockerfiles/
├── src/
│   └── index.ts      # Express server
├── package.json      # Dependencies
├── tsconfig.json     # TypeScript config
└── Dockerfile        # YOU WILL CREATE THIS
```

## Your Task

### Step 1: Create a Dockerfile
Create a file named `Dockerfile` (no extension) in this directory with the following requirements:

1. Start from a Node.js base image (hint: `node:18-alpine` is a good choice)
2. Set the working directory to `/app`
3. Copy the package files and install dependencies
4. Copy the source code
5. Build the TypeScript code
6. Expose port 3000
7. Set the command to run the server

### Step 2: Build Your Image
Once you've created your Dockerfile, build it.

### Step 3: Run Your Container
Run your container.

Then test it by visiting http://localhost:3000

### Step 4: Environment Variables (Bonus)
Try running with custom environment variables.

## Hints
- Remember that Docker builds images in layers
- The order of commands in your Dockerfile matters for caching
- `COPY . .` copies everything, but you might want to be more specific
- You'll need to run `npm run build` to compile TypeScript
- The final command should run the compiled JavaScript, not TypeScript

## Key Concepts to Remember
- **Image vs Container**: An image is a template (like a class), a container is a running instance (like an object)
- **Build vs Run**: `docker build` creates an image, `docker run` creates and starts a container
- **Environment Variables**: Use `-e` flag with docker run or ENV in Dockerfile
- **Port Mapping**: `-p HOST_PORT:CONTAINER_PORT` maps ports between host and container

## Success Criteria
You've completed this task when:
- [ ] You can build your Docker image without errors
- [ ] You can run a container from your image
- [ ] You can access the Express server at http://localhost:3000
- [ ] The `/health` endpoint returns a JSON response
- [ ] You understand the difference between an image and a container

## Challenge (Optional)
Can you optimize your Dockerfile using multi-stage builds to reduce the final image size? Hint: You don't need TypeScript or build tools in the final image!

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

