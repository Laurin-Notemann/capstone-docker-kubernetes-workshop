# SSH Command Reference

## Basic Connection

```bash
# Connect with password
ssh user@hostname

# Connect with specific key
ssh -i ~/.ssh/keyfile user@hostname

# Connect on non-standard port
ssh -p 2222 user@hostname

# Verbose mode (debugging)
ssh -v user@hostname
```

## Running Commands

```bash
# Run single command
ssh user@hostname "command"

# Run multiple commands
ssh user@hostname "command1 && command2"

# Run command with sudo
ssh user@hostname "sudo command"
```

## File Transfer

```bash
# Copy file to server
scp ./local-file.txt user@hostname:/remote/path/

# Copy file from server
scp user@hostname:/remote/file.txt ./local-path/

# Copy directory recursively
scp -r ./local-dir user@hostname:/remote/path/

# Using rsync (better for large transfers)
rsync -avz ./local-dir/ user@hostname:/remote/dir/
```

## SSH Keys

```bash
# Generate new key pair
ssh-keygen -t ed25519 -C "your-email@example.com"

# Copy public key to server
ssh-copy-id user@hostname

# View public key
cat ~/.ssh/id_ed25519.pub
```

## SSH Config (~/.ssh/config)

```
# Basic configuration
Host myserver
  HostName 123.45.67.89
  User root
  IdentityFile ~/.ssh/my_key

# With custom port
Host myserver-alt
  HostName 123.45.67.89
  User deploy
  Port 2222
  IdentityFile ~/.ssh/deploy_key

# Wildcard for all hosts
Host *
  AddKeysToAgent yes
  IdentitiesOnly yes
```

## Useful Shortcuts

```bash
# Keep connection alive
ssh -o ServerAliveInterval=60 user@hostname

# Forward local port to remote
ssh -L 8080:localhost:80 user@hostname

# Forward remote port to local
ssh -R 8080:localhost:3000 user@hostname
```

## Troubleshooting

```bash
# Permission denied - check key permissions
chmod 600 ~/.ssh/id_rsa
chmod 700 ~/.ssh

# Remove old host key
ssh-keygen -R hostname

# Test connection without executing shell
ssh -T user@hostname
```
