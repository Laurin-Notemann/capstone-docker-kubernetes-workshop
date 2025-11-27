# Prerequisites

Before starting the Docker and Kubernetes workshop series, ensure you have the following installed and configured.

## Required Software

### Docker

Install Docker Desktop for your operating system:

- **macOS**: https://docs.docker.com/desktop/install/mac-install/
- **Windows**: https://docs.docker.com/desktop/install/windows-install/
- **Linux**: https://docs.docker.com/desktop/install/linux-install/

Verify installation:

```bash
docker --version
docker compose version
```

### Bun

```bash
# macOS/Linux
curl -fsSL https://bun.sh/install | bash

# Windows (PowerShell)
powershell -c "irm bun.sh/install.ps1 | iex"
```

Verify installation:

```bash
bun --version
```

## Required Knowledge

### Command Line Basics

You should be comfortable with:

- Navigating directories (`cd`, `ls`, `pwd`)
- Creating and editing files
- Running commands with flags/arguments
- Understanding file paths (absolute vs relative)

### Basic Web Development

Understanding of:

- How HTTP requests work (GET, POST)
- What a web server does
- JSON format
- How frontend and backend communicate

### JavaScript/TypeScript Basics

Familiarity with:

- Variables, functions, objects
- Async/await and promises
- Import/export statements
- Basic TypeScript syntax (type annotations)

## Self-Assessment

Complete the self-test in the `SELF_TEST.md` file and work through the tasks.
