output "instance_public_ip" {
  description = "Public IPv4 address of the Wisecow Kubernetes host"
  value       = aws_instance.wisecow_k8s.public_ip
}

output "wisecow_https_url" {
  description = "HTTPS URL for Wisecow via nip.io wildcard DNS"
  value       = "https://wisecow.${aws_instance.wisecow_k8s.public_ip}.nip.io"
}

output "ssh_command" {
  description = "SSH command to connect to the instance"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_instance.wisecow_k8s.public_ip}"
}
