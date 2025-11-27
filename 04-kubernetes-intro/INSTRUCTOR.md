# Kubernetes Introduction - Instructor Guide

## Prerequisites Check

Before starting:

- Docker installed and running
- Basic Docker knowledge (images, containers, compose)
- Ability to read YAML

## Topic 1: Kubernetes Architecture

### Key Concepts

**What is Kubernetes?**

Container orchestration platform. Manages:

- Scheduling containers across nodes
- Scaling and load balancing
- Self-healing (restart failed containers)
- Rolling updates

**Cluster Components**

1. **Control Plane** (Master)

   - API Server: Entry point for all operations
   - Scheduler: Assigns pods to nodes
   - Controller Manager: Maintains desired state
   - etcd: Key-value store for cluster state

2. **Worker Nodes**
   - kubelet: Agent on each node
   - Container runtime: Docker, containerd, etc.
   - kube-proxy: Network rules

**Managed vs Self-Managed**

Cloud providers (GKE, EKS, AKS) manage the control plane. You manage:

- Worker nodes (or use node pools)
- Deployments and services
- Networking policies

Self-managed (kubeadm) requires managing everything.

## Topic 2: Core Resources

### Namespaces

[Namespaces](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/) provide a way to divide cluster resources between multiple users, teams, or projects. Think of them as virtual clusters within a physical cluster.

**Default namespaces:**

| Namespace | Purpose |
|-----------|---------|
| `default` | Resources with no namespace specified |
| `kube-system` | Kubernetes system components |
| `kube-public` | Publicly accessible resources |
| `kube-node-lease` | Node heartbeat data |

**Why use namespaces?**

- **Isolation**: Separate environments (dev, staging, prod) or teams
- **Resource quotas**: Limit CPU/memory per namespace
- **Access control**: RBAC policies per namespace
- **Organization**: Group related resources together

```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: my-app
```

**Working with namespaces:**

```bash
# List namespaces
kubectl get namespaces

# Create namespace
kubectl create namespace my-app

# Run commands in a specific namespace
kubectl get pods -n my-app

# Set default namespace for current context
kubectl config set-context --current --namespace=my-app
```

Resources in different namespaces are isolated by default. To communicate across namespaces, use the full DNS name: `service-name.namespace.svc.cluster.local`

### Pods

Smallest deployable unit. One or more containers that:

- Share network namespace (localhost communication)
- Share storage volumes
- Are scheduled together

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: my-pod
spec:
  containers:
    - name: app
      image: nginx
      ports:
        - containerPort: 80
```

Usually, one container per pod. Exceptions:

- Sidecar containers (logging, proxies)
- Init containers (one-time setup)

### Deployments

Manages pods:

- Desired replica count
- Rolling updates
- Rollback capability

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: my-deployment
spec:
  replicas: 3
  selector:
    matchLabels:
      app: myapp
  template:
    metadata:
      labels:
        app: myapp
    spec:
      containers:
        - name: app
          image: myapp:v1
```

### Services

Expose pods to network:

- ClusterIP: Internal only (default)
- NodePort: Expose on node port
- LoadBalancer: External load balancer (cloud)

```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-service
spec:
  selector:
    app: myapp
  ports:
    - port: 80
      targetPort: 3000
  type: ClusterIP
```

### Other Resources

- **StatefulSets**: For stateful applications (databases)
- **DaemonSets**: One pod per node (monitoring)
- **Jobs/CronJobs**: One-time or scheduled tasks
- **ConfigMaps/Secrets**: Configuration data
- **Namespaces**: Virtual clusters within a cluster

## Topic 3: kubectl Basics

### Essential Commands

```bash
# Cluster info
kubectl cluster-info
kubectl get nodes

# Pods
kubectl get pods
kubectl describe pod <name>
kubectl logs <pod-name>
kubectl exec -it <pod-name> -- sh

# Deployments
kubectl get deployments
kubectl scale deployment <name> --replicas=5
kubectl rollout status deployment <name>
kubectl rollout undo deployment <name>

# Services
kubectl get services
kubectl port-forward service/<name> 8080:80

# Apply manifests
kubectl apply -f manifest.yaml
kubectl delete -f manifest.yaml
```

### Context and Namespace

```bash
# View current context
kubectl config current-context

# Switch context
kubectl config use-context minikube

# Set default namespace
kubectl config set-context --current --namespace=myapp
```

## Topic 4: YAML Manifests

### vs Docker Compose

Docker Compose:

- Single node
- Simpler syntax
- Direct volume mounts
- docker compose commands reads Environment variables from shell

Kubernetes:

- Multi-node
- More verbose
- ConfigMaps/Secrets for config
- kubectl command does not read from shell env vars

### Structure

```yaml
apiVersion: <api-version>
kind: <resource-type>
metadata:
  name: <name>
  namespace: <namespace>
  labels:
    key: value
spec:
  # Resource-specific configuration
```

### Tools

- **Kustomize**: Templating built into kubectl
- **Helm**: Package manager (charts)
- **Skaffold**: Development workflow

For this workshop, we use raw YAML to understand the basics.

## Topic 5: Minikube

### What is Minikube?

Local Kubernetes cluster for development:

- Single-node cluster
- Runs in Docker, VM, or bare metal
- Includes dashboard and addons

### Common Commands

```bash
# Start cluster
minikube start

# Status
minikube status

# Access dashboard
minikube dashboard

# Get service URL
minikube service <service-name> --url

# Stop cluster
minikube stop

# Delete cluster
minikube delete
```

### Docker Images

Minikube has its own Docker daemon. To use local images:

```bash
# Point shell to minikube's Docker
eval $(minikube docker-env)

# Now docker build uses minikube's daemon
docker build -t myapp:local .
```

Then use `imagePullPolicy: Never` in manifests.

### Task 1: Minikube Setup

Students install minikube and verify it works.

Common issues:

- Docker not running
- Insufficient resources
- VT-x/AMD-V not enabled (VM driver)

### Task 2: First Deployment

Students deploy an application and access it.

Key learnings:

- Writing deployment YAML
- Writing service YAML
- Using kubectl apply
- Accessing via minikube service

## Resources

- Kubernetes Documentation: https://kubernetes.io/docs/
- kubectl Cheat Sheet: https://kubernetes.io/docs/reference/kubectl/cheatsheet/
- Minikube Documentation: https://minikube.sigs.k8s.io/docs/
- Learn Kubernetes Basics: https://kubernetes.io/docs/tutorials/kubernetes-basics/
