#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

echo "=== Deploying Samba AD (Active Directory) ==="

MANIFEST_DIR="${LAB_DIR}/09-samba-ad"

echo "Creating namespace..."
kubectl apply -f "${MANIFEST_DIR}/namespace.yaml"

echo "Creating secret..."
kubectl apply -f "${MANIFEST_DIR}/secret.yaml"

echo "Creating TLS certificate..."
kubectl apply -f "${MANIFEST_DIR}/certificate.yaml"

echo "Waiting for certificate to be issued..."
kubectl -n "${LAB_AD_NAMESPACE}" wait --for=condition=Ready certificate/samba-ad-tls --timeout=60s

echo "Creating init script ConfigMap..."
kubectl apply -f "${MANIFEST_DIR}/configmap-init.yaml"

echo "Creating Deployment..."
kubectl apply -f "${MANIFEST_DIR}/deployment.yaml"

echo "Creating Service..."
kubectl apply -f "${MANIFEST_DIR}/service.yaml"

echo "Waiting for Samba AD to be ready..."
kubectl -n "${LAB_AD_NAMESPACE}" rollout status deployment/samba-ad --timeout=180s

echo ""
echo "Samba AD deployed."
echo "  LDAP:  ldap://samba-ad.${LAB_AD_NAMESPACE}.svc.cluster.local:389"
echo "  LDAPS: ldaps://samba-ad.${LAB_AD_NAMESPACE}.svc.cluster.local:636"
echo "  Realm: ${LAB_AD_REALM}"
echo "  Admin: Administrator / ${LAB_ADMIN_PASSWORD}"
echo "  Service account: keycloak-svc / ${LAB_ADMIN_PASSWORD}"
echo "  Users: 16 users with password '${LAB_AD_USER_PASSWORD}'"
