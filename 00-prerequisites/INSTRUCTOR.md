# Prerequisites - Instructor Guide

## Purpose

This section ensures students arrive prepared for the workshops. It is not a taught session but reference material for self-preparation.

## Before the Workshop

Send students this checklist at least one week before the first session:

1. Install Docker Desktop and verify it runs
   - [Windows Installation Guide](https://docs.docker.com/desktop/setup/install/windows-install/)
   - [macOS Installation Guide](https://docs.docker.com/desktop/setup/install/mac-install/)
   - [Linux Installation Guide](https://docs.docker.com/desktop/setup/install/linux/)
2. Install bun and verify it works - [Bun Installation](https://bun.sh/docs/installation)
3. Complete the self-test exercises

## Minimum Requirements

Students must be able to:

- Run `docker --version` successfully
- Run `bun --version` successfully
- Create and run a simple Express server
- Understand what environment variables are

---

## Understanding Docker Desktop

### What Docker Desktop Includes

[Docker Desktop](https://www.docker.com/products/docker-desktop/) bundles several components:

1. **Docker Engine**: The core runtime that builds and runs containers
2. **Docker CLI**: Command-line interface (`docker` and `docker compose` commands)
3. **Docker Compose**: Tool for defining multi-container applications
4. **Docker Dashboard**: GUI for managing containers, images, and volumes
5. **Kubernetes** (optional): Single-node cluster for local development

### System Requirements

**Windows:**
- Windows 10 64-bit: Pro, Enterprise, or Education (Build 19041+)
- WSL 2 backend required ([WSL 2 Installation Guide](https://docs.microsoft.com/en-us/windows/wsl/install))
- 4GB RAM minimum (8GB recommended)
- BIOS-level hardware virtualization enabled

**macOS:**
- macOS 11 (Big Sur) or newer
- Apple Silicon (M1/M2/M3) or Intel processor
- 4GB RAM minimum (8GB recommended)

**Linux:**
- 64-bit Ubuntu, Debian, Fedora, or compatible distribution
- KVM virtualization support
- 4GB RAM minimum

### Why Docker Uses a Linux VM

Containers are a Linux technology. On macOS and Windows, Docker Desktop runs a lightweight Linux virtual machine to provide the Linux kernel that containers require. This is why Docker Desktop uses more resources than on native Linux.

On Windows, Docker can use either:
- **WSL 2 backend** (recommended): Uses Windows Subsystem for Linux
- **Hyper-V backend**: Traditional virtual machine

### Verifying Installation

After installing Docker Desktop, verify it works:

```bash
# Check Docker version
docker --version
# Expected: Docker version 24.x.x or higher

# Check Docker Compose version
docker compose version
# Expected: Docker Compose version v2.x.x

# Run a test container
docker run hello-world
# Should download and run a test image
```

---

## Understanding Bun

### What is Bun?

[Bun](https://bun.sh) is a modern JavaScript runtime designed as a faster alternative to Node.js. It includes:

- **JavaScript/TypeScript runtime**: Execute JS/TS files directly
- **Package manager**: `bun install` (faster than npm/yarn)
- **Bundler**: Build and bundle applications
- **Test runner**: Built-in testing framework

### Why Bun for This Workshop?

1. **Native TypeScript**: No compilation step or `tsconfig.json` required
2. **Speed**: Significantly faster package installation and execution
3. **Simplicity**: Single tool for runtime, packages, and bundling
4. **Compatibility**: Works with most npm packages

### Installation

**macOS/Linux:**
```bash
curl -fsSL https://bun.sh/install | bash
```

**Windows:**
```powershell
powershell -c "irm bun.sh/install.ps1 | iex"
```

**Using npm:**
```bash
npm install -g bun
```

### Verifying Installation

```bash
# Check Bun version
bun --version
# Expected: 1.0.0 or higher

# Create a test file
echo 'console.log("Hello from Bun!")' > test.ts

# Run it directly (no compilation needed)
bun test.ts
```

---

## Terminal Basics

Students should be comfortable with basic terminal commands. Review these if needed:

### Navigation

```bash
# Print current directory
pwd

# List files
ls
ls -la  # Include hidden files with details

# Change directory
cd folder-name
cd ..   # Go up one level
cd ~    # Go to home directory
```

### File Operations

```bash
# Create directory
mkdir my-folder

# Create file
touch file.txt

# View file contents
cat file.txt

# Remove file
rm file.txt

# Remove directory
rm -rf folder-name
```

### Environment Variables

```bash
# View all environment variables
env

# View specific variable
echo $PATH
echo $HOME

# Set temporary variable (current session only)
export MY_VAR="hello"

# Use variable
echo $MY_VAR
```

---

## Code Editor Setup

Any code editor works, but [Visual Studio Code](https://code.visualstudio.com/) is recommended with these extensions:

- [Docker Extension](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.vscode-docker): Container management and Dockerfile syntax
- [YAML Extension](https://marketplace.visualstudio.com/items?itemName=redhat.vscode-yaml): YAML syntax highlighting and validation

---

## Troubleshooting Common Issues

### Docker Desktop Won't Start

**Windows:**
- Ensure WSL 2 is installed: `wsl --install`
- Enable virtualization in BIOS
- Run as administrator

**macOS:**
- Grant permissions in System Preferences > Security & Privacy
- On Apple Silicon, ensure Rosetta is installed: `softwareupdate --install-rosetta`

**Linux:**
- Check Docker daemon status: `sudo systemctl status docker`
- Add user to docker group: `sudo usermod -aG docker $USER` (then log out/in)

### "Permission Denied" Errors

On Linux, if you see "permission denied" when running Docker commands:

```bash
# Add your user to the docker group
sudo usermod -aG docker $USER

# Log out and back in, then verify
groups  # Should include 'docker'
```

### Slow Performance

Docker Desktop can be resource-intensive. Tips:

- Allocate sufficient RAM in Docker Desktop settings (4GB minimum)
- On Windows, use WSL 2 backend instead of Hyper-V
- Close unused containers: `docker container prune`
- Remove unused images: `docker image prune`

---

## Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Desktop Overview](https://docs.docker.com/desktop/)
- [Bun Documentation](https://bun.sh/docs)
- [VS Code Download](https://code.visualstudio.com/)
- [Terminal Basics Guide](https://ubuntu.com/tutorials/command-line-for-beginners)
