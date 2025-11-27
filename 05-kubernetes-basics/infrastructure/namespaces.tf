# Create namespaces for each student
resource "google_container_cluster" "workshop_namespaces" {
  depends_on = [google_container_node_pool.workshop_nodes]
  count      = 0  # Placeholder - namespaces created via kubectl
  
  # Required arguments (not used since count = 0)
  name     = "placeholder"
  location = var.zone
}

# Note: Kubernetes namespace creation is handled by the script
# scripts/create-student-configs.sh after cluster is ready

# This file is a placeholder to document the namespace strategy:
# - Each student gets namespace "student-XX" (student-01, student-02, etc.)
# - RBAC limits students to their namespace only
# - kubeconfig files are generated per student
