# Task 1: Minikube Setup

## Installation

### macOS

```bash
# Install kubectl
brew install kubectl

# Install minikube
brew install minikube
```

### Windows

```powershell
# Install kubectl
choco install kubernetes-cli

# Install minikube
choco install minikube
```

### Linux

```bash
# Install kubectl
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Install minikube
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube
```

## Task

### 1. Start Minikube

```bash
minikube start
```

This creates a local Kubernetes cluster using Docker.

### 2. Verify Installation

```bash
# Check kubectl connects to cluster
kubectl cluster-info

# View nodes
kubectl get nodes

# Check minikube status
minikube status
```

### 3. Run Verification Script

```bash
./verify.sh
```

### 4. Explore the Dashboard

```bash
minikube dashboard
```

This opens the Kubernetes dashboard in your browser.

### 5. Run a Test Pod

```bash
kubectl run nginx --image=nginx:alpine

kubectl get pods

kubectl port-forward pod/nginx 8080:80
```

Visit http://localhost:8080 to see nginx.

### 6. Clean Up

```bash
kubectl delete pod nginx
```

## Verification

- minikube start completes successfully
- kubectl get nodes shows one node in "Ready" state
- verify.sh passes all checks
- Test pod runs and is accessible

## Tips

- If minikube fails to start, try `minikube delete` then `minikube start`
- Docker must be running before starting minikube
- Increase resources if needed: `minikube start --memory=4096 --cpus=2`

## Useful Commands

```bash
# Stop cluster (preserves state)
minikube stop

# Delete cluster completely
minikube delete

# SSH into minikube node
minikube ssh

# View logs
minikube logs
```
