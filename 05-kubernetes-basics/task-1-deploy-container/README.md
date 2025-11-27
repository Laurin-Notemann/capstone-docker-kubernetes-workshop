# Task 1: Deploy Container

## Prerequisites

- kubeconfig file from instructor (kubeconfig-student-XX.yaml)
- kubectl installed

## Setup

Set your kubeconfig:

```bash
export KUBECONFIG=$PWD/kubeconfig-student-XX.yaml
```

Verify connection:

```bash
kubectl get pods
```

You should see "No resources found" (empty namespace).

## Task

### 1. Build and Push Image

Since this is a real cluster (not minikube), you need to push your image to a registry.

Option A: Use Docker Hub

```bash
docker build -t <YOUR_DOCKERHUB_USERNAME>/k8s-app:v1 .
docker push <YOUR_DOCKERHUB_USERNAME>/k8s-app:v1
```

Option B: Use a pre-built public image

```bash
# Skip building, use nginx:alpine or similar
```

### 2. Create Deployment

Create a deployment YAML that:

- Runs your image (or nginx:alpine)
- Has 2 replicas
- Exposes port 80 (or 3000 for custom image)

Apply it:

```bash
kubectl apply -f deployment.yaml
```

### 3. Verify Pods Running

```bash
kubectl get pods
kubectl describe pod <pod-name>
```

### 4. Create Service

Create a ClusterIP service to expose the deployment internally.

```bash
kubectl apply -f service.yaml
```

### 5. Test Access

Port-forward to test locally:

```bash
kubectl port-forward service/k8s-app 8080:80
```

Visit http://localhost:8080

## Useful Commands

```bash
# See all resources in namespace
kubectl get all

# View pod logs
kubectl logs <pod-name>

# Describe any resource
kubectl describe <resource-type> <name>

# Delete and recreate
kubectl delete -f deployment.yaml
kubectl apply -f deployment.yaml
```
