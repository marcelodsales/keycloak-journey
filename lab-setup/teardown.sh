#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

echo "=============================================="
echo "  Mediterranean Holdings Lab Teardown"
echo "=============================================="
echo ""
echo "This will remove all lab components from the cluster."
echo "Press Ctrl+C within 5 seconds to cancel."
sleep 5

echo ""
echo "=== Removing Keycloak ==="
kubectl delete keycloak mediterranean-kc -n "${LAB_KEYCLOAK_NAMESPACE}" --ignore-not-found
kubectl delete statefulset postgresql-keycloak -n "${LAB_KEYCLOAK_NAMESPACE}" --ignore-not-found
kubectl delete svc postgresql-keycloak -n "${LAB_KEYCLOAK_NAMESPACE}" --ignore-not-found
kubectl delete pvc postgresql-keycloak -n "${LAB_KEYCLOAK_NAMESPACE}" --ignore-not-found
kubectl delete secret keycloak-db-secret keycloak-tls-secret corporate-ca-pem mediterranean-kc-initial-admin -n "${LAB_KEYCLOAK_NAMESPACE}" --ignore-not-found
kubectl delete certificate keycloak-tls -n "${LAB_KEYCLOAK_NAMESPACE}" --ignore-not-found
kubectl delete namespace "${LAB_KEYCLOAK_NAMESPACE}" --ignore-not-found

echo ""
echo "=== Removing Keycloak Operator ==="
kubectl delete subscription keycloak-operator -n keycloak --ignore-not-found
kubectl delete operatorgroup keycloak-operator-group -n keycloak --ignore-not-found
kubectl delete namespace keycloak --ignore-not-found

echo ""
echo "=== Removing Samba AD ==="
kubectl delete -f "${LAB_DIR}/09-samba-ad/deployment.yaml" --ignore-not-found
kubectl delete -f "${LAB_DIR}/09-samba-ad/service.yaml" --ignore-not-found
kubectl delete -f "${LAB_DIR}/09-samba-ad/configmap-init.yaml" --ignore-not-found
kubectl delete -f "${LAB_DIR}/09-samba-ad/certificate.yaml" --ignore-not-found
kubectl delete -f "${LAB_DIR}/09-samba-ad/secret.yaml" --ignore-not-found
kubectl delete namespace "${LAB_AD_NAMESPACE}" --ignore-not-found

echo ""
echo "=== Removing Monitoring ==="
helm uninstall kube-prometheus-stack -n "${LAB_MONITORING_NAMESPACE}" 2>/dev/null || true
kubectl delete -f "${LAB_DIR}/08-monitoring/ingress.yaml" --ignore-not-found
kubectl delete -f "${LAB_DIR}/08-monitoring/certificate.yaml" --ignore-not-found
kubectl delete namespace "${LAB_MONITORING_NAMESPACE}" --ignore-not-found

echo ""
echo "=== Removing Headlamp ==="
helm uninstall headlamp -n "${LAB_HEADLAMP_NAMESPACE}" 2>/dev/null || true
kubectl delete -f "${LAB_DIR}/07-headlamp/certificate.yaml" --ignore-not-found
kubectl delete -f "${LAB_DIR}/07-headlamp/cluster-role-binding.yaml" --ignore-not-found
kubectl delete namespace "${LAB_HEADLAMP_NAMESPACE}" --ignore-not-found

echo ""
echo "=== Removing cert-manager ==="
kubectl delete clusterissuer mediterranean-ca-issuer --ignore-not-found
kubectl delete secret mediterranean-ca-key-pair -n cert-manager --ignore-not-found
helm uninstall cert-manager -n cert-manager 2>/dev/null || true
kubectl delete namespace cert-manager --ignore-not-found

echo ""
echo "=== Removing ingress-nginx ==="
helm uninstall ingress-nginx -n ingress-nginx 2>/dev/null || true
kubectl delete namespace ingress-nginx --ignore-not-found

echo ""
echo "Teardown complete. K3s and system components were kept."
echo "To fully remove K3s: /usr/local/bin/k3s-uninstall.sh"
