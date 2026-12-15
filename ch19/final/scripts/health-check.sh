#!/bin/bash
# Multi-site health check script
# Checks Keycloak /lb-check and Infinispan health across both sites

set -euo pipefail

KEYCLOAK_URL="https://auth.mediterranean.com"
INFINISPAN_URL="https://infinispan.mediterranean.svc:11222"
INFINISPAN_USER="developer"
INFINISPAN_PASS="infinispan-secret"
EXPECTED_NODES=3

echo "=== Keycloak /lb-check ==="
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "${KEYCLOAK_URL}/lb-check")
if [ "$HTTP_CODE" = "200" ]; then
    echo "HEALTHY (HTTP ${HTTP_CODE})"
else
    echo "UNHEALTHY (HTTP ${HTTP_CODE})"
fi

echo ""
echo "=== Infinispan Cache Manager Health ==="
curl -s "${INFINISPAN_URL}/rest/v2/cache-managers/default/health/status"
echo ""

echo ""
echo "=== Infinispan Cache Health (detailed) ==="
curl -u "${INFINISPAN_USER}:${INFINISPAN_PASS}" -s \
  "${INFINISPAN_URL}/rest/v2/cache-managers/default/health" \
  | jq 'if .cluster_health.health_status == "HEALTHY"
        and (all(.cache_health[].status; . == "HEALTHY"))
        then "HEALTHY" else "UNHEALTHY" end'

echo ""
echo "=== Infinispan Cluster Distribution ==="
curl -u "${INFINISPAN_USER}:${INFINISPAN_PASS}" -s \
  "${INFINISPAN_URL}/rest/v2/cluster?action=distribution" \
  | jq --argjson expectedCount ${EXPECTED_NODES} \
    'if map(select(.node_addresses | length > 0)) | length == $expectedCount
     then "HEALTHY" else "UNHEALTHY" end'

echo ""
echo "=== Kubernetes Infinispan Status ==="
kubectl get infinispan -n mediterranean-prod -o json \
  | jq '.items[].status.conditions' \
  | jq 'map({(.type): .status})' \
  | jq 'reduce .[] as $item ([]; . + [keys[] | select($item[.] != "True")]) |
        if length == 0 then "HEALTHY" else "UNHEALTHY: " + (join(", ")) end'
