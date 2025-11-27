# Docker Advanced

This workshop covers deploying Docker applications to a VPS, including SSH, Docker Hub, reverse proxies with Traefik, and CI/CD pipelines.

## Prerequisites

- Completed 01-docker-beginner and 02-docker-intermediate
- Understanding of multi-stage Dockerfiles
- Docker Hub account (free)
- Domain name (required for Traefik tasks)

## Infrastructure

This workshop requires a VPS. See the `infrastructure/` folder for Terraform files to provision a Hetzner VPS.

### Quick Start (Instructor)

```bash
cd infrastructure
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your Hetzner API token
terraform init
terraform apply
```

### Connecting

After provisioning:

```bash
./scripts/get-server-info.sh
```

To remove the server:

```bash
terraform destroy
```
