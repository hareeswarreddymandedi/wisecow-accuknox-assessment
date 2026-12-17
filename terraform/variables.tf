variable "aws_region" {
  description = "AWS region to deploy the Wisecow Kubernetes host"
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "EC2 instance type (t3.small recommended for k3s + cert-manager)"
  type        = string
  default     = "t3.small"
}

variable "key_name" {
  description = "Existing AWS EC2 key pair name for SSH access"
  type        = string
  default     = "wisecow-key"
}

variable "allowed_ssh_cidr" {
  description = "CIDR block allowed to SSH into the instance (restrict to your IP in production)"
  type        = string
  default     = "0.0.0.0/0"
}
