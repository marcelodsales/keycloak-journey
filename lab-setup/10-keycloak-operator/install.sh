#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

echo "=== Installing Keycloak Operator via OLM ==="

# Step 1: Install OLM if not present
if kubectl get deployment olm-operator -n olm &>/dev/null; then
  echo "OLM is already installed. Skipping."
else
  echo "Installing OLM..."
  curl -sL https://github.com/operator-framework/operator-lifecycle-manager/releases/latest/download/install.sh | bash -s
  echo "Waiting for OLM..."
  kubectl -n olm rollout status deployment/olm-operator --timeout=120s
  kubectl -n olm rollout status deployment/catalog-operator --timeout=120s
fi

# Step 2: Install Keycloak Operator
if kubectl get deployment keycloak-operator -n keycloak &>/dev/null; then
  echo "Keycloak Operator is already installed. Skipping."
else
  echo "Creating keycloak namespace..."
  kubectl create namespace keycloak --dry-run=client -o yaml | kubectl apply -f -

  echo "Creating Keycloak Operator subscription..."
  kubectl apply -f "${LAB_DIR}/10-keycloak-operator/subscription.yaml"

  echo "Waiting for Keycloak Operator..."
  for i in $(seq 1 30); do
    if kubectl -n keycloak get deployment keycloak-operator &>/dev/null; then
      kubectl -n keycloak rollout status deployment/keycloak-operator --timeout=120s
      break
    fi
    echo "  Waiting for operator deployment to appear... ($i/30)"
    sleep 10
  done
fi

echo "Verifying CRDs..."
kubectl get crds | grep keycloak

echo "Keycloak Operator installed."
