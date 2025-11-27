output "cluster_name" {
  description = "GKE cluster name"
  value       = google_container_cluster.workshop.name
}

output "cluster_endpoint" {
  description = "GKE cluster endpoint"
  value       = google_container_cluster.workshop.endpoint
  sensitive   = true
}

output "get_credentials_command" {
  description = "Command to get kubectl credentials"
  value       = "gcloud container clusters get-credentials ${google_container_cluster.workshop.name} --zone ${var.zone} --project ${var.project_id}"
}

output "student_count" {
  description = "Number of student namespaces to create"
  value       = var.student_count
}
