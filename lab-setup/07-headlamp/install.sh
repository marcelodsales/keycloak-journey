#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

echo "=== Installing Headlamp (Kubernetes Dashboard) ==="

if kubectl -n "${LAB_HEADLAMP_NAMESPACE}" get deployment headlamp &>/dev/null; then
  echo "Headlamp is already installed. Skipping."
else
  helm repo add headlamp https://kubernetes-sigs.github.io/headlamp/ 2>/dev/null || true
  helm repo update headlamp

  helm install headlamp headlamp/headlamp \
    --namespace "${LAB_HEADLAMP_NAMESPACE}" \
    --create-namespace \
    --version "${LAB_HEADLAMP_VERSION}" \
    -f "${LAB_DIR}/07-headlamp/values.yaml"

  kubectl -n "${LAB_HEADLAMP_NAMESPACE}" rollout status deployment/headlamp --timeout=120s
fi

echo "Applying TLS certificate..."
kubectl apply -f "${LAB_DIR}/07-headlamp/certificate.yaml"

echo "Applying ClusterRoleBinding..."
kubectl apply -f "${LAB_DIR}/07-headlamp/cluster-role-binding.yaml"

echo ""
echo "Headlamp is available at: https://${LAB_HEADLAMP_HOSTNAME}"
echo ""
echo "Generate a login token with:"
echo "  kubectl create token headlamp --namespace ${LAB_HEADLAMP_NAMESPACE} --duration=8760h"
