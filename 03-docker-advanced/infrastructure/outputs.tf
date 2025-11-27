output "server_ip" {
  description = "Public IP address of the server"
  value       = hcloud_server.workshop.ipv4_address
}

output "server_status" {
  description = "Server status"
  value       = hcloud_server.workshop.status
}

output "ssh_command" {
  description = "SSH command to connect to the server"
  value       = "ssh root@${hcloud_server.workshop.ipv4_address}"
}
