#!/bin/bash

echo "=== Kubernetes Setup Verification ==="
echo ""

# Check kubectl
echo "Checking kubectl..."
if command -v kubectl &> /dev/null; then
    echo "[PASS] kubectl is installed: $(kubectl version --client -o json | grep -o '"gitVersion":"[^"]*"' | head -1)"
else
    echo "[FAIL] kubectl is not installed"
    exit 1
fi

# Check minikube
echo ""
echo "Checking minikube..."
if command -v minikube &> /dev/null; then
    echo "[PASS] minikube is installed: $(minikube version --short)"
else
    echo "[FAIL] minikube is not installed"
    exit 1
fi

# Check cluster is running
echo ""
echo "Checking cluster status..."
if minikube status | grep -q "Running"; then
    echo "[PASS] minikube cluster is running"
else
    echo "[FAIL] minikube cluster is not running"
    echo "       Run: minikube start"
    exit 1
fi

# Check kubectl can connect
echo ""
echo "Checking kubectl connection..."
if kubectl cluster-info &> /dev/null; then
    echo "[PASS] kubectl can connect to cluster"
else
    echo "[FAIL] kubectl cannot connect to cluster"
    exit 1
fi

# Check node is ready
echo ""
echo "Checking node status..."
if kubectl get nodes | grep -q "Ready"; then
    echo "[PASS] Node is in Ready state"
else
    echo "[FAIL] Node is not ready"
    exit 1
fi

echo ""
echo "=== All checks passed! ==="
echo ""
echo "You are ready for the next task."
