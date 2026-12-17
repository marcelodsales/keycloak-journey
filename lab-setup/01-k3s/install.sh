#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

echo "=== Installing K3s (single-node, without Traefik) ==="

if command -v kubectl &>/dev/null && kubectl get nodes &>/dev/null 2>&1; then
  echo "K3s is already installed and running. Skipping."
  exit 0
fi

# Traefik is disabled because the lab uses ingress-nginx instead.
curl -sfL https://get.k3s.io | INSTALL_K3S_CHANNEL="${LAB_K3S_CHANNEL}" \
  INSTALL_K3S_EXEC="--disable=traefik" sh -

mkdir -p "$HOME/.kube"
sudo cp /etc/rancher/k3s/k3s.yaml "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"
chmod 600 "$HOME/.kube/config"

echo "Waiting for node to be Ready..."
kubectl wait --for=condition=Ready node --all --timeout=120s

echo "K3s installed. Node status:"
kubectl get nodes -o wide
