# Task 2: First Deployment

Build the Docker image:

```bash
# Point to minikube's Docker daemon
eval $(minikube docker-env)

# Build image
docker build -t k8s-demo:v1 .
```

## Task

### 1. Create a Deployment

Create a file `k8s/deployment.yaml` with the following requirements:

- apiVersion: apps/v1
- kind: Deployment
- Name: k8s-demo
- 2 replicas
- Container image: k8s-demo:v1
- Container port: 3000
- imagePullPolicy: Never (use local image)

Apply it:

```bash
kubectl apply -f k8s/deployment.yaml
```

### 2. Verify Deployment

```bash
kubectl get deployments
kubectl get pods
kubectl describe deployment k8s-demo
```

### 3. Create a Service

Create a file `k8s/service.yaml`:

- apiVersion: v1
- kind: Service
- Name: k8s-demo
- Type: NodePort
- Port: 80, targetPort: 3000
- Selector matching deployment labels

Apply it:

```bash
kubectl apply -f k8s/service.yaml
```

### 4. Access the Application

```bash
minikube service k8s-demo --url
```

Open the URL in your browser or use curl.

### 5. Scale the Deployment

```bash
kubectl scale deployment k8s-demo --replicas=5
kubectl get pods
```

### 6. Update the Application

Make a change to the code, rebuild:

```bash
docker build -t k8s-demo:v2 .
```

Update the deployment image:

```bash
kubectl set image deployment/k8s-demo k8s-demo=k8s-demo:v2
kubectl rollout status deployment/k8s-demo
```

### 7. Rollback (Optional)

```bash
kubectl rollout undo deployment/k8s-demo
```

## Verification

- Deployment creates pods
- Service exposes the application
- Application is accessible via minikube service
- Scaling changes the number of pods
- Image update triggers rolling deployment

## Tips

- Use `kubectl describe pod <name>` to debug issues
- Use `kubectl logs <pod>` to view application logs
- `imagePullPolicy: Never` is crucial for local images

## Useful Commands

```bash
# Watch pods in real-time
kubectl get pods -w

# View deployment rollout history
kubectl rollout history deployment/k8s-demo

# Port forward to a specific pod
kubectl port-forward pod/<pod-name> 8080:3000

# Execute command in pod
kubectl exec -it <pod-name> -- sh
```
