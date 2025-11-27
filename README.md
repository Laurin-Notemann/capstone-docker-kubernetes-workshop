# Docker and Kubernetes Workshop Series

A comprehensive workshop series covering Docker fundamentals through Kubernetes deployment.

## How to Use This Repository

This repository is designed for three use cases:

1. **Instructors**: Pick up and teach with detailed instructor guides
2. **Self-learners**: Progress through workshops independently
3. **AI-assisted learning**: Use with AI assistants following the teaching guide

> Ideally open the md files in a Markdown viewer.

## Workshops

| Workshop               | Description                                 |
| ---------------------- | ------------------------------------------- |
| 00-prerequisites       | Setup and knowledge verification            |
| 01-docker-beginner     | Environment variables, Dockerfiles, Compose |
| 02-docker-intermediate | Multi-stage builds, volumes, networks       |
| 03-docker-advanced     | VPS deployment, Traefik, CI/CD              |
| 04-kubernetes-intro    | K8s concepts, minikube, first deployment    |
| 05-kubernetes-basics   | Real clusters, Helm, ingress                |

## Getting Started

### For Students

1. Complete [00-prerequisites](./00-prerequisites/) first
2. Progress through workshops in order
3. Read the INSTRUCTOR.md files to get information about the topic
4. Each task folder has a README with instructions

### For Instructors

Each workshop contains:

- `README.md` - Student-facing overview
- `INSTRUCTOR.md` - Detailed teaching notes
- `task-X-*/` - Individual tasks with code and instructions

### For AI-Assisted Learning

See [ai-teaching-guide.md](./ai-teaching-guide.md) for guidelines on using AI assistants with this material. Ideally add when using cursor add this add a rule in your .cursor folder.

## Requirements

Additional requirements for specific workshops:

- **Docker Advanced**: Hetzner account, domain name
- **Kubernetes Basics**: Google Cloud account, domain name

Follow the README in each task folder for specific instructions.
