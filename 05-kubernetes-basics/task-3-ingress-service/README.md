# Task 3: Ingress and Services

## Prerequisites

- Traefik running in the cluster
- Domain name pointing to cluster's external IP

## Setup

Get the external IP:

```bash
kubectl get svc traefik -n traefik
```

Point your domain (or subdomain) A record to this IP.

## Task

### 1. Ensure Your Deployment is Running

From task-1, verify your deployment and service are running:

```bash
kubectl get deployments
kubectl get services
```

### 2. Create Ingress Resource

Create `k8s/ingress.yaml`:

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: my-app-ingress
  annotations:
    # Use Traefik as ingress controller
    kubernetes.io/ingress.class: traefik
spec:
  rules:
    - host: your-subdomain.yourdomain.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: k8s-app # Your service name from task-1
                port:
                  number: 80
```

Replace `your-subdomain.yourdomain.com` with your actual domain.

### 3. Apply Ingress

```bash
kubectl apply -f k8s/ingress.yaml
```

### 4. Verify Ingress

```bash
kubectl get ingress
kubectl describe ingress my-app-ingress
```

### 5. Test Access

Wait for DNS propagation (can take minutes), then:

```bash
curl http://your-subdomain.yourdomain.com
```

Or open in browser.

## Adding HTTPS (Bonus)

For automatic HTTPS with Let's Encrypt, add these annotations:

```yaml
metadata:
  annotations:
    traefik.ingress.kubernetes.io/router.entrypoints: websecure
    traefik.ingress.kubernetes.io/router.tls: "true"
    traefik.ingress.kubernetes.io/router.tls.certresolver: letsencrypt
```

Note: Requires cert-manager or Traefik's built-in ACME.

## Useful Commands

```bash
# List all ingresses
kubectl get ingress

# Describe for debugging
kubectl describe ingress my-app-ingress

# Check Traefik logs
kubectl logs -n traefik -l app.kubernetes.io/name=traefik

# Test DNS resolution
dig your-subdomain.yourdomain.com
nslookup your-subdomain.yourdomain.com
```
