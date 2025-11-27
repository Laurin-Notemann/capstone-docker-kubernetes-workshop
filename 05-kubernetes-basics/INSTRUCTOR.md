# Kubernetes Basics - Instructor Guide

### Infrastructure Setup

#### Cost Warning

**GKE clusters cost money!**

Estimated costs:

- Small cluster (2 e2-small nodes): ~$50-100/day
- Control plane: ~$0.10/hour (GKE Autopilot: free)
- Load balancer: ~$0.025/hour + data transfer
- **Plan to destroy immediately after workshop**

### Provisioning (takes about 20 mins)

```bash
cd infrastructure
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with:
# - GCP project ID
# - Number of students
export PROJECT_ID= <you-project-id>
gcloud auth application-default login
gcloud services enable container.googleapis.com --project=$PROJECT_ID
terraform init
terraform apply
```

**What Terraform creates:**

- GKE cluster with specified number of nodes
- One namespace per student
- RBAC roles restricting students to their namespace
- Service accounts for kubectl access

### Student Access

After provisioning, generate student configs:

```bash
cd infrastructure
./scripts/create-student-configs.sh
```

**Note:** The script automatically gets cluster credentials before creating namespaces. Make sure you have cluster-admin permissions (default when using `gcloud container clusters get-credentials`).

This creates:

- kubeconfig files for each student
- Namespace per student (student-01, student-02, etc.)
- RBAC restricting students to their namespace

Distribute the kubeconfig files to students. They use them with:

```bash
export KUBECONFIG=/path/to/student-01-kubeconfig.yaml
kubectl get pods  # Works only in their namespace
```

## Topic 1: Managed Kubernetes

### Why Managed?

[Managed Kubernetes](https://cloud.google.com/kubernetes-engine/docs/concepts/types-of-clusters) services handle the complex parts:

| Managed by Provider     | Managed by You            |
| ----------------------- | ------------------------- |
| Control plane           | Worker node configuration |
| etcd backups            | Deployments and services  |
| Kubernetes upgrades     | Application scaling       |
| API server availability | Monitoring and logging    |
| Control plane security  | Network policies          |

### Cost Considerations

Kubernetes costs add up quickly:

| Component        | Typical Cost       |
| ---------------- | ------------------ |
| Control plane    | $0 - $0.10/hour    |
| Nodes (VMs)      | $20-100/month each |
| Load balancers   | $20/month each     |
| Persistent disks | $0.04/GB/month     |
| Egress traffic   | $0.12/GB           |

**Cost comparison for a simple web app:**

| Platform                | Monthly Cost |
| ----------------------- | ------------ |
| Single VPS + Docker     | $5-20        |
| Kubernetes (minimal)    | $100-200     |
| Kubernetes (production) | $300+        |

For small applications, a single VPS with Docker Compose is often more cost-effective.

### Provider Comparison

| Provider                                                                      | Strengths                                   | Considerations          |
| ----------------------------------------------------------------------------- | ------------------------------------------- | ----------------------- |
| [GKE](https://cloud.google.com/kubernetes-engine) (Google)                    | Most mature, autopilot mode, integrated GCP | Lock-in to GCP          |
| [EKS](https://aws.amazon.com/eks/) (AWS)                                      | AWS integration, Fargate option             | Complex IAM setup       |
| [AKS](https://azure.microsoft.com/en-us/products/kubernetes-service/) (Azure) | Windows containers, AD integration          | Azure-specific features |
| [DigitalOcean K8s](https://www.digitalocean.com/products/kubernetes)          | Simple, affordable                          | Fewer features          |
| [Linode LKE](https://www.linode.com/products/kubernetes/)                     | Cost-effective, simple                      | Smaller ecosystem       |
| [Civo](https://www.civo.com/)                                                 | Fast provisioning, K3s-based                | Newer platform          |

### GKE Specifics

[Google Kubernetes Engine](https://cloud.google.com/kubernetes-engine/docs) offers:

**Cluster modes:**

- **Standard**: Full control over node configuration
- **Autopilot**: Google manages nodes, pay per pod resources

**Features:**

- Integrated container registry (gcr.io, Artifact Registry)
- Cloud Load Balancing
- Stackdriver monitoring/logging
- Workload Identity (IAM for pods)

```bash
# Authenticate with GCP
gcloud auth login

# Configure kubectl for GKE
gcloud container clusters get-credentials CLUSTER_NAME --zone ZONE --project PROJECT

# Verify
kubectl get nodes
```

### Task 1: Deploy Container

Reinforcement of kubernetes-intro. Students deploy to their namespace.

**Expected outcome:**

1. Deploy application using Deployment manifest
2. Create Service to expose it
3. Verify pod is running

**Verification commands:**

```bash
# Check namespace
kubectl config view --minify -o jsonpath='{..namespace}'

# Check pods
kubectl get pods

# Check service
kubectl get svc

# Port forward to test
kubectl port-forward svc/my-app 8080:80
```

**Common issues:**

| Problem           | Cause                  | Solution            |
| ----------------- | ---------------------- | ------------------- |
| Pod stuck Pending | Insufficient resources | Check node capacity |
| ImagePullBackOff  | Wrong image name       | Verify image exists |
| CrashLoopBackOff  | Application error      | Check logs          |

## Topic 2: Helm

### What is Helm?

[Helm](https://helm.sh/) is the package manager for Kubernetes. It solves:

- **Complexity**: Package multiple Kubernetes resources together
- **Templating**: Parameterize configurations
- **Versioning**: Track releases and rollback
- **Sharing**: Distribute applications as charts

**Terminology:**

| Term           | Description                                        |
| -------------- | -------------------------------------------------- |
| **Chart**      | Package of Kubernetes resources (like npm package) |
| **Release**    | Instance of a chart running in cluster             |
| **Repository** | Collection of charts (like npm registry)           |
| **Values**     | Configuration parameters for a chart               |

### Helm Architecture

```
┌─────────────────────┐
│     values.yaml     │  ← Your configuration
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│    Chart Templates  │  ← Parameterized YAML
│  (deployment.yaml,  │
│   service.yaml...)  │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Rendered Manifests │  ← Actual Kubernetes resources
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│  Kubernetes Cluster │
└─────────────────────┘
```

### Installation

```bash
# macOS
brew install helm

# Windows
choco install kubernetes-helm

# Linux
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
```

### Basic Commands

```bash
# Add repository
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo add traefik https://traefik.github.io/charts
helm repo update

# Search for charts
helm search repo nginx
helm search hub nginx  # Search Artifact Hub

# Show chart info
helm show chart bitnami/nginx
helm show values bitnami/nginx  # Show default values

# Install chart
helm install my-nginx bitnami/nginx

# Install with custom values
helm install my-nginx bitnami/nginx -f values.yaml
helm install my-nginx bitnami/nginx --set replicaCount=3

# Install in specific namespace
helm install my-nginx bitnami/nginx -n my-namespace --create-namespace

# List releases
helm list
helm list -A  # All namespaces

# Get release info
helm status my-nginx
helm get values my-nginx

# Upgrade release
helm upgrade my-nginx bitnami/nginx -f new-values.yaml

# Rollback
helm rollback my-nginx 1  # Rollback to revision 1
helm history my-nginx     # View revision history

# Uninstall
helm uninstall my-nginx
```

### Values Files

Override default chart values:

```yaml
# values.yaml
replicaCount: 3

image:
  repository: nginx
  tag: "1.25"

resources:
  limits:
    cpu: 100m
    memory: 128Mi
  requests:
    cpu: 50m
    memory: 64Mi

ingress:
  enabled: true
  hostname: myapp.example.com
```

```bash
helm install my-nginx bitnami/nginx -f values.yaml
```

### When NOT to Use Helm

- **Learning Kubernetes**: Hides complexity, harder to understand what's happening
- **Simple deployments**: Overhead not worth it for a few resources
- **Need fine-grained control**: Templates can be limiting
- **Debugging**: Harder to troubleshoot templated resources

For this workshop, we use Helm for Traefik because it simplifies CRD installation and configuration.

### Task 2: Traefik Helm

Students install Traefik using Helm.

**Note:** May need cluster-wide permissions for CRDs. Options:

1. Pre-install Traefik as cluster admin
2. Grant students CRD permissions
3. Use shared Traefik installation

**Installation steps:**

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update
helm install traefik traefik/traefik
```

## Topic 3: Ingress

### Concept

[Ingress](https://kubernetes.io/docs/concepts/services-networking/ingress/) provides HTTP(S) routing to services:

```
Internet → Load Balancer → Ingress Controller → Service → Pods
                               │
                               ├─ app.example.com → frontend-svc
                               ├─ api.example.com → backend-svc
                               └─ app.example.com/admin → admin-svc
```

**Features:**

- Host-based routing (`app.example.com` → service A)
- Path-based routing (`/api` → service A, `/web` → service B)
- TLS termination (HTTPS)
- Load balancing

### Components

**1. Ingress Controller** (runs in cluster):

The actual proxy that routes traffic. Common options:

| Controller                                                                               | Description                         |
| ---------------------------------------------------------------------------------------- | ----------------------------------- |
| [nginx-ingress](https://kubernetes.github.io/ingress-nginx/)                             | Most popular, Kubernetes-maintained |
| [Traefik](https://doc.traefik.io/traefik/providers/kubernetes-ingress/)                  | Modern, automatic configuration     |
| [HAProxy](https://haproxy-ingress.github.io/)                                            | High performance                    |
| [Contour](https://projectcontour.io/)                                                    | Envoy-based                         |
| [Cloud Load Balancers](https://cloud.google.com/kubernetes-engine/docs/concepts/ingress) | GKE, EKS, AKS native                |

**2. Ingress Resource** (configuration):

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: my-ingress
  annotations:
    kubernetes.io/ingress.class: traefik
spec:
  rules:
    - host: app.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: frontend
                port:
                  number: 80
          - path: /api
            pathType: Prefix
            backend:
              service:
                name: backend
                port:
                  number: 3000
```

### Path Types

| Type                     | Behavior              | Example Match                                |
| ------------------------ | --------------------- | -------------------------------------------- |
| `Exact`                  | Exact path match only | `/foo` matches `/foo`, not `/foo/bar`        |
| `Prefix`                 | Path prefix match     | `/foo` matches `/foo`, `/foo/bar`, `/foobar` |
| `ImplementationSpecific` | Controller decides    | Varies                                       |

### TLS Configuration

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: my-ingress
  annotations:
    traefik.ingress.kubernetes.io/router.entrypoints: websecure
    traefik.ingress.kubernetes.io/router.tls: "true"
spec:
  tls:
    - hosts:
        - app.example.com
      secretName: app-tls-secret # Contains certificate
  rules:
    - host: app.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: my-service
                port:
                  number: 80
```

### Traefik as Ingress Controller

[Traefik](https://doc.traefik.io/traefik/providers/kubernetes-ingress/) provides:

- Automatic service discovery
- Let's Encrypt integration
- Dashboard for monitoring
- Middleware (auth, rate limiting, headers)

**Install with Helm:**

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update

helm install traefik traefik/traefik \
  --namespace traefik \
  --create-namespace \
  --set dashboard.enabled=true
```

**Traefik-specific annotations:**

```yaml
annotations:
  traefik.ingress.kubernetes.io/router.entrypoints: websecure
  traefik.ingress.kubernetes.io/router.tls: "true"
  traefik.ingress.kubernetes.io/router.middlewares: default-redirect-https@kubernetescrd
```

### Task 3: Ingress Service

Students create ingress rules to expose their service.

**Requirements:**

- Domain/subdomain pointing to cluster's external IP
- Traefik installed and running

**Debugging:**

```bash
# Check ingress
kubectl get ingress
kubectl describe ingress my-ingress

# Check Traefik logs
kubectl logs -n traefik deployment/traefik

# Verify external IP
kubectl get svc -n traefik traefik
```

## Cleanup

**Critical to avoid costs!**

```bash
cd infrastructure
terraform destroy
```

Or manually in GCP Console:

1. Delete GKE cluster
2. Delete any remaining load balancers
3. Delete persistent disks

Verify no resources remain:

```bash
gcloud container clusters list
gcloud compute forwarding-rules list
gcloud compute disks list
```

## Resources

- [GKE Documentation](https://cloud.google.com/kubernetes-engine/docs)
- [Helm Documentation](https://helm.sh/docs/)
- [Helm Hub (Artifact Hub)](https://artifacthub.io/)
- [Ingress Documentation](https://kubernetes.io/docs/concepts/services-networking/ingress/)
- [Traefik Kubernetes Ingress](https://doc.traefik.io/traefik/providers/kubernetes-ingress/)
- [nginx Ingress Controller](https://kubernetes.github.io/ingress-nginx/)
- [cert-manager](https://cert-manager.io/docs/) - Automatic TLS certificates
