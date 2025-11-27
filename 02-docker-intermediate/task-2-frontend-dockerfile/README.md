# Task 2: Frontend Dockerfile

```bash
bun install # in task 2 folder
bun dev
```

Open http://localhost:5173

## Background

Frontend applications are static files served by a web server. Unlike backends, they cannot read environment variables at runtime because they run in the browser.

Configuration must be set at build time using build args, which get bundled into the JavaScript.

## Task

Create a Dockerfile that:

1. Uses a build stage with oven/bun:1.3-alpine
2. Accepts a build arg `VITE_API_URL` with a default value
3. Builds the Vite application
4. Uses nginx:alpine as the production image
5. Copies only the built files to nginx

## Verification

```bash
# Build with default API URL
docker build -t frontend-app .

# Build with custom API URL
docker build --build-arg VITE_API_URL=https://api.example.com -t frontend-app .

# Run
docker run -p 8080:80 frontend-app
```

Open http://localhost:8080 and check the console or network tab to see which API URL is configured.

## Tips

- Vite uses `import.meta.env.VITE_*` for environment variables
- Build args need to be declared with ARG before they can be used
- Use `ENV` to make the ARG available during the build step
- nginx default config serves from /usr/share/nginx/html

## Useful Commands

```bash
# Check what is in the built image
docker run --rm frontend-app ls -la /usr/share/nginx/html

# View nginx logs
docker run -p 8080:80 frontend-app
```
