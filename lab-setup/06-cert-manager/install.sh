#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

echo "=== Installing cert-manager ==="

if kubectl get namespace cert-manager &>/dev/null; then
  echo "cert-manager namespace already exists. Checking deployment..."
  if kubectl -n cert-manager get deployment cert-manager &>/dev/null; then
    echo "cert-manager is already installed. Skipping Helm install."
  fi
else
  helm install cert-manager oci://quay.io/jetstack/charts/cert-manager \
    --namespace cert-manager \
    --create-namespace \
    --version "${LAB_CERT_MANAGER_VERSION}" \
    --set crds.enabled=true

  echo "Waiting for cert-manager to be ready..."
  kubectl -n cert-manager rollout status deployment/cert-manager --timeout=120s
  kubectl -n cert-manager rollout status deployment/cert-manager-webhook --timeout=120s
fi

CA_KEY="${LAB_DIR}/05-pki/output/ca.key"
CA_CRT="${LAB_DIR}/05-pki/output/ca.crt"

if [ ! -f "$CA_KEY" ] || [ ! -f "$CA_CRT" ]; then
  echo "ERROR: CA files not found. Run 04-pki/generate-ca.sh first."
  exit 1
fi

echo "Creating CA Secret..."
if kubectl -n cert-manager get secret mediterranean-ca-key-pair &>/dev/null; then
  echo "Secret mediterranean-ca-key-pair already exists. Skipping."
else
  kubectl create secret tls mediterranean-ca-key-pair \
    --cert="$CA_CRT" \
    --key="$CA_KEY" \
    --namespace=cert-manager
fi

echo "Creating ClusterIssuer..."
kubectl apply -f "${LAB_DIR}/06-cert-manager/cluster-issuer.yaml"

echo "Verifying ClusterIssuer..."
kubectl wait --for=condition=Ready clusterissuer/mediterranean-ca-issuer --timeout=30s
echo "cert-manager installed and ClusterIssuer ready."
