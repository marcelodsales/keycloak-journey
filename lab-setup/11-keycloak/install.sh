#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

MANIFEST_DIR="${LAB_DIR}/11-keycloak"

echo "=== Deploying Keycloak (dev environment) ==="

echo "Creating namespace..."
kubectl apply -f "${MANIFEST_DIR}/namespace.yaml"

echo "Creating database secret..."
kubectl apply -f "${MANIFEST_DIR}/db-secret.yaml"

echo "Creating TLS certificate..."
kubectl apply -f "${MANIFEST_DIR}/certificate.yaml"

echo "Waiting for certificate to be issued..."
kubectl -n "${LAB_KEYCLOAK_NAMESPACE}" wait --for=condition=Ready certificate/keycloak-tls --timeout=60s

echo "Creating corporate CA secret for truststore..."
CA_CRT="${LAB_DIR}/05-pki/output/ca.crt"
if [ ! -f "$CA_CRT" ]; then
  echo "ERROR: CA certificate not found at ${CA_CRT}. Run 05-pki/generate-ca.sh first."
  exit 1
fi

kubectl -n "${LAB_KEYCLOAK_NAMESPACE}" create secret generic corporate-ca-pem \
  --from-file=ca.crt="$CA_CRT" \
  --dry-run=client -o yaml | kubectl apply -f -

echo "Creating PostgreSQL PVC..."
kubectl apply -f "${MANIFEST_DIR}/db-pvc.yaml"

echo "Creating PostgreSQL StatefulSet..."
kubectl apply -f "${MANIFEST_DIR}/db-statefulset.yaml"

echo "Creating PostgreSQL Service..."
kubectl apply -f "${MANIFEST_DIR}/db-service.yaml"

echo "Waiting for PostgreSQL..."
kubectl -n "${LAB_KEYCLOAK_NAMESPACE}" rollout status statefulset/postgresql-keycloak --timeout=120s

echo "Creating Keycloak CR..."
kubectl apply -f "${MANIFEST_DIR}/keycloak-cr.yaml"

echo "Waiting for Keycloak to be ready..."
for i in $(seq 1 30); do
  READY=$(kubectl -n "${LAB_KEYCLOAK_NAMESPACE}" get keycloak mediterranean-kc -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null || echo "Unknown")
  if [ "$READY" = "True" ]; then
    echo "Keycloak is ready."
    break
  fi
  echo "  Waiting for Keycloak... ($i/30, status: $READY)"
  sleep 10
done

echo ""
echo "Keycloak deployed."
echo "  URL:      https://${LAB_KEYCLOAK_HOSTNAME}"
echo "  Admin:    admin"
echo "  Password: (auto-generated, retrieve with command below)"
echo ""
echo "  kubectl -n ${LAB_KEYCLOAK_NAMESPACE} get secret mediterranean-kc-initial-admin \\"
echo "    -o jsonpath='{.data.password}' | base64 -d && echo"
