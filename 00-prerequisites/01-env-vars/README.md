# Exercise 1: Environment Variables

```bash
cd 00-prerequisites/01-env-vars
bun install
```

## Task

1. Create a `.env` file based on `.env.example`
2. Set your own values for the variables
3. Run the script and verify it reads your values

```bash
bun index.ts
```

## Expected Output

The script should print the values you set in your `.env` file.

## Verification

If you see your custom values printed, you understand how environment variables work.

Try also:

- Running with an inline override: `MY_NAME="Override" bun index.ts`
- Exporting a variable: `export MY_NAME="Exported" && bun index.ts`
