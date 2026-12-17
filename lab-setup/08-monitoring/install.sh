#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

echo "=== Installing Prometheus + Grafana (kube-prometheus-stack) ==="

if kubectl -n "${LAB_MONITORING_NAMESPACE}" get deployment kube-prometheus-stack-operator &>/dev/null; then
  echo "kube-prometheus-stack is already installed. Skipping."
else
  helm repo add prometheus-community https://prometheus-community.github.io/helm-charts 2>/dev/null || true
  helm repo update prometheus-community

  kubectl create namespace "${LAB_MONITORING_NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

  helm install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
    --namespace "${LAB_MONITORING_NAMESPACE}" \
    -f "${LAB_DIR}/08-monitoring/values.yaml"

  echo "Waiting for Prometheus Operator..."
  kubectl -n "${LAB_MONITORING_NAMESPACE}" rollout status deployment/kube-prometheus-stack-operator --timeout=180s

  echo "Waiting for Grafana..."
  kubectl -n "${LAB_MONITORING_NAMESPACE}" rollout status deployment/kube-prometheus-stack-grafana --timeout=180s
fi

echo "Applying TLS certificate for Grafana..."
kubectl apply -f "${LAB_DIR}/08-monitoring/certificate.yaml"

echo "Applying Ingress for Grafana..."
kubectl apply -f "${LAB_DIR}/08-monitoring/ingress.yaml"

echo ""
echo "Grafana is available at: https://${LAB_GRAFANA_HOSTNAME}"
echo "  User:     admin"
echo "  Password: ${LAB_ADMIN_PASSWORD}"
