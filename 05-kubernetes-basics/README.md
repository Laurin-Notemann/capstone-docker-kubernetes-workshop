# Kubernetes Basics

This workshop covers working with a real Kubernetes cluster, deploying applications, and exposing them via ingress.

## Prerequisites

- Understanding of kubectl and basic YAML manifests
- Domain name (for ingress tasks)

## Topics Covered

1. Working with managed Kubernetes clusters
2. Deployments and services (reinforcement)
3. Helm package manager
4. Ingress controllers and routing

## Infrastructure

This workshop requires a Kubernetes cluster. See the `infrastructure/` folder for Terraform files to provision a Google Cloud GKE cluster.

### Quick Start (takes about 20 min to provision) (Instructor)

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

### Student Setup

Each student receives:

- kubeconfig file for their namespace
- Instructions to connect
