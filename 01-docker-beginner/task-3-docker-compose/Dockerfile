# Dockerfile with intentional errors for learning purposes
FROM oven/bun:1.3-alpine

COPY . .

RUN bun install

EXPOSE 8080

CMD ["bun", "src/index.ts"]

