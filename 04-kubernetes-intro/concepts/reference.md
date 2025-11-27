# Kubernetes Concepts Reference

### Cluster

A set of nodes (machines) running containerized applications managed by Kubernetes.

### Control Plane

The brain of the cluster. Makes global decisions (scheduling) and detects/responds to events.

### Node

A worker machine (VM or physical). Runs pods and is managed by the control plane.

### kubelet

Agent running on each node. Ensures containers are running in pods.

## Workloads

### Pod

Smallest deployable unit. One or more containers with shared storage/network.

### Deployment

Manages pods. Defines desired state, handles updates and rollbacks.

### ReplicaSet

Ensures a specified number of pod replicas are running. Usually managed by Deployments.

### StatefulSet

Like Deployment but for stateful applications. Provides stable identities and storage.

### DaemonSet

Ensures a pod runs on all (or some) nodes. Used for node-level operations like logging.

### Job

Creates pods that run to completion. For batch processing.

### CronJob

Creates Jobs on a schedule.

## Networking

### Service

Exposes pods to network traffic. Types:

- **ClusterIP**: Internal only (default)
- **NodePort**: Exposes on each node's IP
- **LoadBalancer**: External load balancer
- **ExternalName**: Maps to external DNS

### Ingress

HTTP(S) routing to services. Like a reverse proxy (Traefik, nginx).

### NetworkPolicy

Firewall rules for pod communication.

## Configuration

### ConfigMap

Non-sensitive configuration data. Key-value pairs.

### Secret

Sensitive data (passwords, tokens). Base64 encoded, not encrypted by default.

### Environment Variables

Can come from ConfigMaps, Secrets, or be set directly.

## Storage

### Volume

Directory accessible to containers in a pod. Many types available.

### PersistentVolume (PV)

Cluster-level storage resource. Provisioned by admin or dynamically.

### PersistentVolumeClaim (PVC)

Request for storage. Pods use PVCs, which bind to PVs.

## Organization

### Namespace

Virtual cluster within a cluster. Isolates resources.

### Labels

Key-value pairs attached to objects. Used for selection and organization.

### Selectors

Query labels to find objects.

### Annotations

Non-identifying metadata. For tools, libraries, clients.

## Scaling

### Horizontal Pod Autoscaler (HPA)

Automatically scales pods based on CPU/memory or custom metrics.

### Vertical Pod Autoscaler (VPA)

Automatically adjusts resource requests and limits.

### Cluster Autoscaler

Automatically adjusts the number of nodes.

## Commands Quick Reference

```bash
# Cluster
kubectl cluster-info
kubectl get nodes

# Workloads
kubectl get pods
kubectl get deployments
kubectl describe pod <name>
kubectl logs <pod>
kubectl exec -it <pod> -- sh

# Services
kubectl get services
kubectl port-forward svc/<name> 8080:80

# Apply/Delete
kubectl apply -f file.yaml
kubectl delete -f file.yaml

# Scaling
kubectl scale deployment <name> --replicas=3

# Rollout
kubectl rollout status deployment <name>
kubectl rollout undo deployment <name>

# Debug
kubectl get events
kubectl describe <resource> <name>
```
