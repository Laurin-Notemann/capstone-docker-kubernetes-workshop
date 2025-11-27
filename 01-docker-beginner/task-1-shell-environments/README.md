## Shell Environments - .env and dotenv Basics

### Goal

Run the server with environment variables loaded from a `.env` file (no code changes to the hardcoded default).

### Prepare task

```bash
bun install
```

```bash
cp .env.example .env
```

```bash
bun dev
```

Open `http://localhost:3000`.

### Your Tasks

1. Change `PORT` in `.env` to `4000`, restart, and confirm the port changes

2. Temporarily override at runtime `PORT=5000 bun dev`

3. Export in your shell (lasts only for this shell session):

   `export PORT=6000`

   `bun dev`
