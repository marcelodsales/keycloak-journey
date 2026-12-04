#!/bin/bash
# Realm export procedure for Keycloak on Kubernetes
# Scale down, run export in temporary pod, copy files, scale up

set -euo pipefail

NAMESPACE="mediterranean-prod"
KC_CR="mediterranean-kc"
KC_IMAGE="quay.io/keycloak/keycloak:26.8.2"
REALM="mediterranean"
EXPORT_DIR="./realm-export"

echo "=== Step 1: Scale down Keycloak ==="
kubectl patch keycloak "$KC_CR" -n "$NAMESPACE" --type merge \
    -p '{"spec":{"instances":0}}'
kubectl wait --for=jsonpath='{.status.instances}'=0 \
    keycloak/"$KC_CR" -n "$NAMESPACE" --timeout=120s

echo "=== Step 2: Run export in temporary pod ==="
kubectl run kc-export -n "$NAMESPACE" --restart=Never \
    --image="$KC_IMAGE" \
    --env=KC_DB=postgres \
    --env=KC_DB_URL="jdbc:postgresql://postgresql-prod.database.svc.cluster.local:5432/keycloak" \
    --env=KC_DB_USERNAME="$(kubectl get secret keycloak-db-secret -n "$NAMESPACE" -o jsonpath='{.data.username}' | base64 -d)" \
    --env=KC_DB_PASSWORD="$(kubectl get secret keycloak-db-secret -n "$NAMESPACE" -o jsonpath='{.data.password}' | base64 -d)" \
    --command -- /bin/sh -c \
    "/opt/keycloak/bin/kc.sh export --dir /tmp/export --realm $REALM --users realm_file && echo Export complete && sleep infinity"

echo "=== Step 3: Wait for export to complete ==="
kubectl logs -f kc-export -n "$NAMESPACE" &
LOG_PID=$!
until kubectl logs kc-export -n "$NAMESPACE" 2>/dev/null | grep -q "Export complete"; do
    sleep 5
done
kill $LOG_PID 2>/dev/null || true

echo "=== Step 4: Copy files and cleanup ==="
mkdir -p "$EXPORT_DIR"
kubectl cp "$NAMESPACE/kc-export:/tmp/export" "$EXPORT_DIR"
kubectl delete pod kc-export -n "$NAMESPACE"

echo "=== Step 5: Scale up Keycloak ==="
kubectl patch keycloak "$KC_CR" -n "$NAMESPACE" --type merge \
    -p '{"spec":{"instances":2}}'

echo "=== Export complete. Files in $EXPORT_DIR ==="
ls -la "$EXPORT_DIR"
