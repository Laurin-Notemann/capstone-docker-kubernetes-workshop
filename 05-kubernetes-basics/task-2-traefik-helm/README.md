# Task 2: Traefik with Helm

## Install Helm

If not already installed:

**macOS**

```bash
brew install helm
```

**Windows**

```bash
choco install kubernetes-helm
```

**Linux**

```bash
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
```

## Task

Note: Depending on cluster permissions, Traefik may already be installed by the instructor. Check first:

```bash
kubectl get pods -n traefik
```

If Traefik is already running, skip to Task 3.

### 1. Add Traefik Helm Repository

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update
```

### 2. View Available Values

```bash
helm show values traefik/traefik > default-values.yaml
```

Review the options available.

### 3. Install Traefik

Using the provided values.yaml:

```bash
helm install traefik traefik/traefik \
  --namespace traefik \
  --create-namespace \
  -f values.yaml
```

### 4. Verify Installation

```bash
# Check pods
kubectl get pods -n traefik

# Check services
kubectl get svc -n traefik

# Get external IP (may take a minute)
kubectl get svc traefik -n traefik -w
```

### 5. Access Dashboard (Optional)

Port-forward to access the dashboard:

```bash
kubectl port-forward -n traefik svc/traefik 9000:9000
```

Visit http://localhost:9000/dashboard/

## Useful Commands

```bash
# List Helm releases
helm list -A

# Upgrade release
helm upgrade traefik traefik/traefik -n traefik -f values.yaml

# Uninstall release
helm uninstall traefik -n traefik

# View release history
helm history traefik -n traefik
```
