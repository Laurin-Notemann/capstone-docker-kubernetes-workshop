# Task 1: SSH Basics

## Prerequisites

- Server IP address (from instructor or infrastructure setup)
- SSH key pair (or password if configured)

## Task

### 1. Connect to the Server

```bash
ssh root@<SERVER_IP>
```

If using a specific key:

```bash
ssh -i ~/.ssh/your_key root@<SERVER_IP>
```

### 2. Verify Docker is Installed

```bash
docker --version
docker compose version
```

### 3. Run Your First Container on the Server

```bash
docker run -d -p 80:80 nginx:alpine
```

Visit `http://<SERVER_IP>` in your browser. You should see the nginx welcome page.

### 4. Check Container Status

```bash
docker ps
docker logs <container_id>
```

### 5. Clean Up

```bash
docker stop <container_id>
docker rm <container_id>
```

## Verification

- Successfully connected via SSH
- Ran nginx container
- Accessed it via browser
- Cleaned up the container

## Tips

- Use `exit` or Ctrl+D to disconnect from SSH
- Use `-v` flag with ssh for verbose output if having issues
- Check `~/.ssh/known_hosts` if getting host key warnings

## Bonus: SSH Config

Create `~/.ssh/config` on your local machine:

```
Host workshop
  HostName <SERVER_IP>
  User root
  IdentityFile ~/.ssh/your_key
```

Then connect with just:

```bash
ssh workshop
```
