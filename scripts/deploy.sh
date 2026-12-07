#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
PROFILE=sentiment-lab
mkdir -p evidence
exec > >(tee evidence/deploy.log) 2>&1
set -x
minikube start -p "$PROFILE" --driver=docker --cpus=4 --memory=8192mb --nodes=2 --kubernetes-version=v1.34.0
kubectl config use-context "$PROFILE"
minikube -p "$PROFILE" addons enable ingress
minikube -p "$PROFILE" addons enable metrics-server
kubectl get nodes -o wide
# Build in Docker Desktop and distribute the image to both Minikube nodes.
docker build -t sentiment:1.0.0 .
docker image ls sentiment:1.0.0
SIZE=$(docker image inspect sentiment:1.0.0 --format '{{.Size}}')
echo "Image size: $SIZE bytes"
if (( SIZE >= 150000000 )); then echo 'WARNING: image is not below 150 MB'; fi
minikube -p "$PROFILE" image load sentiment:1.0.0 --overwrite=true
kubectl apply -f k8s/app.yaml
kubectl -n sentiment rollout status deployment/sentiment --timeout=300s
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts --force-update
helm repo update
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack -n monitoring --create-namespace -f k8s/monitoring-values.yaml --wait --timeout 15m
kubectl apply -f k8s/monitor.yaml -f k8s/dashboard.yaml
kubectl -n sentiment get deploy,pods,svc,ingress,hpa -o wide
kubectl -n monitoring get pods
