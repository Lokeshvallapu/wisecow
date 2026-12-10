# Wisecow on Kubernetes

Containerised deployment of the [Wisecow](https://github.com/nyrahul/wisecow) app with a CI/CD pipeline and TLS.

## What is included
- `Dockerfile`: Ubuntu 22.04 image with fortune-mod, fortunes-min, cowsay and netcat; runs as a non-root user
- `k8s/`: Deployment (2 replicas, probes, resource limits), Service, and TLS Ingress
- `.github/workflows/ci-cd.yaml`: build and push the image, then deploy
- `scripts/`: Problem 2 Bash scripts

## Build and run locally
    docker build -t wisecow:local .
    docker run -d -p 4499:4499 --name wisecow wisecow:local
    curl http://127.0.0.1:4499

## Deploy to Kubernetes
    kubectl apply -f k8s/deployment.yaml -f k8s/service.yaml
    kubectl get pods

## TLS
TLS terminates at the NGINX Ingress. A self-signed certificate for `wisecow.local` is stored as a Kubernetes TLS secret (key and cert are not committed).

    openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout tls.key -out tls.crt -subj "/CN=wisecow.local/O=wisecow"
    kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key
    kubectl apply -f k8s/ingress.yaml
    kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8443:443
    curl -k --resolve wisecow.local:8443:127.0.0.1 https://wisecow.local:8443

## CI/CD
On every push to `main`:
1. `build-and-push` (GitHub-hosted) builds the image and pushes the `latest` and commit-SHA tags to Docker Hub.
2. `deploy` (self-hosted runner with access to the local cluster) applies the manifests, sets the image to the commit SHA, and waits for the rollout.

Required secrets: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`.

## Problem 2 scripts
- `scripts/health_monitor.sh`: checks CPU, memory, disk and process count against thresholds and logs alerts. Run it on a Linux host, or in a container.
- `scripts/app_health_check.sh <url>`: reports UP (HTTP 2xx/3xx) or DOWN.

## Screenshots

![Actions](screenshots/actions-green.png)
![Kubernetes resources](screenshots/kubectl-resources.png)
![HTTPS](screenshots/https-cow.png)
![Health monitor](screenshots/health-monitor.png)
![App health check](screenshots/app-health-check.png)

## Sample output
The app returns a random fortune each time it is called:

![Sample output](screenshots/sampleoutput.png)
