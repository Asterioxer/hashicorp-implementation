output "consul_server_public_ips" {
  description = "Public IPs of Consul servers"
  value       = aws_instance.consul_server[*].public_ip
}

output "nomad_server_public_ips" {
  description = "Public IPs of Nomad servers"
  value       = aws_instance.nomad_server[*].public_ip
}

output "vault_server_public_ips" {
  description = "Public IPs of Vault servers"
  value       = aws_instance.vault_server[*].public_ip
}

output "worker_public_ips" {
  description = "Public IPs of Worker nodes"
  value       = aws_instance.worker[*].public_ip
}
