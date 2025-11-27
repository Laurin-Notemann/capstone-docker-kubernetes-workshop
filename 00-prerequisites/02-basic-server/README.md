# Exercise 2: Basic Server

```bash
cd 00-prerequisites/02-basic-server
bun install
```

## Task

The `index.ts` file has a partially implemented server. Complete it by:

1. Adding a GET endpoint at `/hello` that returns `{ "message": "Hello World" }`
2. Adding a POST endpoint at `/echo` that returns whatever JSON body was sent to it

## Running

```bash
bun dev
```

## Testing

Test your endpoints:

```bash
# Test /hello
curl http://localhost:3000/hello

# Test /echo
curl -X POST http://localhost:3000/echo \
  -H "Content-Type: application/json" \
  -d '{"test": "data"}'
```

## Expected Output

```bash
# /hello should return:
{"message":"Hello World"}

# /echo should return:
{"test":"data"}
```
