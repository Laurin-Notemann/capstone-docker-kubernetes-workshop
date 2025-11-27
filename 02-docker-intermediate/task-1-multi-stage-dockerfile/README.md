# Task 1: Multi-Stage Dockerfile

## Setup

```bash
bun install
bun dev
```

Verify the server runs at http://localhost:3000

## Task

Create a Dockerfile that:

1. Uses a build stage to compile TypeScript
2. Uses a production stage with only compiled output
3. Properly caches dependencies (package.json copied before source)
4. Uses build args for NODE_ENV
5. Has an entrypoint that allows argument override

## Requirements

- Base image: oven/bun:1.3-alpine
- Final image should not contain TypeScript source files
- Final image should not contain devDependencies

## Verification

Build and run your image:

```bash
docker build -t multi-stage-app .
docker run -p 3000:3000 multi-stage-app
```

Check the image size:

```bash
docker images multi-stage-app
```

A well-optimized image should be under 200MB.

## Tips

- Use `AS <name>` to name your build stages
- Use `COPY --from=<stage>` to copy between stages
- The `--production` flag or `NODE_ENV=production` affects which dependencies are installed
- Use `--progress=plain` with docker build to debug issues

## Useful Commands

```bash
# Build with visible output
docker build --progress=plain -t multi-stage-app .

# Build with specific build arg
docker build --build-arg NODE_ENV=development -t multi-stage-app .

# Check what is in the image
docker run --rm multi-stage-app ls -la /app

# Run with custom command
docker run -p 3000:3000 multi-stage-app bun dist/index.js
```
