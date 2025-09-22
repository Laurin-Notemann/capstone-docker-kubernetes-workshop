## Shell Environments - .env and dotenv Basics

### Objective
- Run the server with environment variables loaded from a `.env` file (no code changes to the hardcoded default).

### What you have
- `index.ts` loads environment variables via `dotenv`.
- `server.ts` defines the Express app.

### Do this
1. Install dependencies:
   ```bash
   npm install
   ```
2. Create a `.env` from the example:
   ```bash
   cp .env.example .env
   ```
3. Start the server:
   ```bash
   npm run dev
   ```
4. Open `http://localhost:3000`.

Why it works: `index.ts` reads `process.env.PORT` (from `.env`) and falls back to `3005` if it's missing. With `PORT=3000` in `.env`, it runs on 3000 without changing the hardcoded default.

### Try these
- Change `PORT` in `.env` to `4000`, restart, and confirm the port changes.
- Temporarily override at runtime:
  ```bash
  PORT=5000 npm run dev
  ```
- Export in your shell (lasts only for this shell session):
  ```bash
  export PORT=6000
  npm run dev
  ```

### Concepts
- `.env` files are for local settings. They are not loaded automatically by Node; libraries like `dotenv` load them.
- `export VAR=value` sets a variable in your current shell session; it is lost when you close the shell.
- Shell startup files like `.bashrc`/`.zshrc` run when a new shell starts; placing `export` lines there makes variables available in every new shell.

### Files in this folder
- `.env.example` — sample variables; copy to `.env` and edit.
- `index.ts` — loads dotenv and starts the server.
- `server.ts` — Express app definition.
