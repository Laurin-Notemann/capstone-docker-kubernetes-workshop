terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# GKE Cluster
resource "google_container_cluster" "workshop" {
  name     = "k8s-workshop"
  location = var.zone

  # Start with a default node pool and remove it
  remove_default_node_pool = true
  initial_node_count       = 1

  # Workload Identity
  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }
}

# Node Pool
resource "google_container_node_pool" "workshop_nodes" {
  name       = "workshop-nodes"
  location   = var.zone
  cluster    = google_container_cluster.workshop.name
  node_count = var.node_count

  node_config {
    preemptible  = true  # Cheaper, but can be preempted
    machine_type = var.machine_type

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform"
    ]
  }
}
