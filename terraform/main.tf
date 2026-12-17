data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_security_group" "wisecow_k8s_sg" {
  name        = "wisecow-k8s-sg"
  description = "Security group for Wisecow k3s cluster (SSH, HTTP, HTTPS, K8s API)"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    description = "HTTP (redirects to HTTPS)"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS (TLS Wisecow app)"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Kubernetes API (for GitHub Actions CD)"
    from_port   = 6443
    to_port     = 6443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "wisecow-k8s-sg"
    Project = "accuknox-wisecow"
  }
}

resource "aws_instance" "wisecow_k8s" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.wisecow_k8s_sg.id]

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }

  user_data = <<-USERDATA
    #!/usr/bin/env bash
    set -euxo pipefail

    apt-get update && apt-get install -y docker.io curl git
    usermod -aG docker ubuntu

    PUBLIC_IP=$(curl -s http://checkip.amazonaws.com)
    curl -sfL https://get.k3s.io | INSTALL_K3S_EXEC="--disable traefik --tls-san $PUBLIC_IP --write-kubeconfig-mode 644" sh -

    export KUBECONFIG=/etc/rancher/k3s/k3s.yaml
    until kubectl get nodes >/dev/null 2>&1; do sleep 5; done

    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml
    kubectl apply -f https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.yaml
  USERDATA

  tags = {
    Name    = "wisecow-k8s-lab"
    Project = "accuknox-wisecow"
  }
}
