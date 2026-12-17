# AccuKnox DevOps Trainee Practical Assessment

## Problem Statement 1: Wisecow on Kubernetes with CI/CD & TLS

- **Containerization (`Dockerfile`):** Built on `debian:bookworm-slim` with `fortune-mod`, `fortunes-min`, `cowsay`, and `netcat-openbsd`, `/usr/games` in `PATH`, running as a non-root user (`wisecow`, UID 10001) on port `4499`.
- **Kubernetes Manifests (`k8s/`):**
  - `deployment.yaml`: 2 replicas with CPU/memory requests & limits and TCP readiness/liveness probes.
  - `service.yaml`: `ClusterIP` service exposing port `80 -> 4499`.
  - `issuer.yaml` & `ingress.yaml` (**TLS Challenge Goal**): NGINX Ingress Controller + `cert-manager` issuing TLS certificates and enforcing HTTPS redirects (`force-ssl-redirect: "true"`).
- **CI/CD Pipeline (`.github/workflows/ci-cd.yml`):**
  - **CI (`build-and-push`):** Automatically builds and pushes the Docker image tagged with `:latest` and `:<commit-sha>` to Docker Hub on every push to `main`.
  - **CD (`deploy` - Challenge Goal):** Connects to the Kubernetes cluster via `KUBE_CONFIG_DATA`, applies manifests, updates the deployment image to the new commit SHA, and verifies rollout status.

## Problem Statement 2: Automation Scripts (`scripts/`)

1. **System Health Monitoring Script (`scripts/system_health_monitor.sh`):**
   - Monitors CPU, memory, root disk usage, and running process count against configurable thresholds (default `80%` / `300` processes).
   - Logs timestamped metrics and alerts to both stdout and `system_health.log`, printing the top 5 CPU processes on breach.
   - Usage: `./scripts/system_health_monitor.sh`
2. **Application Health Checker (`scripts/app_health_checker.py`):**
   - Checks application availability via HTTP status codes (`2xx`/`3xx` = `UP`, errors/timeouts = `DOWN`) with latency measurement, retries, and optional `--insecure` for self-signed TLS endpoints.
   - Usage: `python3 scripts/app_health_checker.py https://<your-endpoint> --insecure`

## Infrastructure as Code (`terraform/`)

Provisions the AWS EC2 host (`t3.small`, Ubuntu 24.04 LTS, 20 GiB `gp3`), Security Group (ports `22`, `80`, `443`, `6443`), and bootstraps Docker, `k3s`, NGINX Ingress Controller, and `cert-manager` automatically via `user_data`.

    cd terraform
    terraform init
    terraform plan
    terraform apply
**Proof of Deployment**

1. Live Wisecow App over HTTPS (Let's Encrypt TLS)

<img width="683" height="359" alt="image" src="https://github.com/user-attachments/assets/137e2960-d431-45ca-a089-877bd9e14bfd" />

2. GitHub Actions CI/CD Pipeline

<img width="683" height="360" alt="image" src="https://github.com/user-attachments/assets/db242dc0-225b-4375-942d-ce44bff2f83c" />



