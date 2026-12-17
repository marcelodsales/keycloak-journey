#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

echo "=== Installing ingress-nginx ==="

if kubectl -n ingress-nginx get deployment ingress-nginx-controller &>/dev/null; then
  echo "ingress-nginx is already installed. Skipping."
  exit 0
fi

helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx 2>/dev/null || true
helm repo update ingress-nginx

helm install ingress-nginx ingress-nginx/ingress-nginx \
  --namespace ingress-nginx \
  --create-namespace \
  --set controller.extraArgs.enable-ssl-passthrough="" \
  --set controller.watchIngressWithoutClass=true

echo "Waiting for ingress-nginx controller..."
kubectl -n ingress-nginx rollout status deployment/ingress-nginx-controller --timeout=180s

echo "Verifying IngressClass..."
kubectl get ingressclass

echo "ingress-nginx installed with ssl-passthrough enabled."
