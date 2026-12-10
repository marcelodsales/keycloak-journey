#!/bin/bash
# Multi-site recovery procedure
# Run from the OFFLINE site to resynchronize with the active site

set -euo pipefail

NAMESPACE="mediterranean"
KC_CR="mediterranean-kc"
ACTIVE_SITE="site-a"
OFFLINE_SITE="site-b"

echo "=== Step 1: Shut down Keycloak on offline site ==="
kubectl patch keycloak "$KC_CR" -n "$NAMESPACE" --type merge \
    -p '{"spec":{"instances":0}}'
kubectl wait --for=jsonpath='{.status.instances}'=0 \
    keycloak/"$KC_CR" -n "$NAMESPACE" --timeout=120s

echo "=== Step 2: Disable replication from offline to active ==="
echo "Run from Infinispan CLI on the OFFLINE site:"
echo "  site take-offline --all-caches --site=${ACTIVE_SITE}"
echo "  site status --all-caches --site=${ACTIVE_SITE}"
echo "  Expected: {\"status\": \"offline\"}"
echo ""
echo "Press Enter when done..."
read -r

echo "=== Step 3: Clear all caches on offline site ==="
echo "Run from Infinispan CLI on the OFFLINE site:"
echo "  clearcache actionTokens"
echo "  clearcache authenticationSessions"
echo "  clearcache loginFailures"
echo "  clearcache work"
echo ""
echo "WARNING: Verify replication is offline BEFORE clearing."
echo "If replication is still active, clearcache propagates to the active site."
echo ""
echo "Press Enter when done..."
read -r

echo "=== Step 4: Re-enable replication ==="
echo "Run from Infinispan CLI on the OFFLINE site:"
echo "  site bring-online --all-caches --site=${ACTIVE_SITE}"
echo "  site status --all-caches --site=${ACTIVE_SITE}"
echo "  Expected: {\"status\": \"online\"}"
echo ""
echo "Press Enter when done..."
read -r

echo "=== Step 5: Push state from active to offline ==="
echo "Run from Infinispan CLI on the ACTIVE site:"
echo "  site push-site-state --all-caches --site=${OFFLINE_SITE}"
echo "  site push-site-status --cache=actionTokens"
echo "  site push-site-status --cache=authenticationSessions"
echo "  site push-site-status --cache=loginFailures"
echo "  site push-site-status --cache=work"
echo "  Expected: {\"${OFFLINE_SITE}\": \"OK\"} for each cache"
echo ""
echo "Press Enter when done..."
read -r

echo "=== Step 6: Restart Keycloak on offline site ==="
kubectl patch keycloak "$KC_CR" -n "$NAMESPACE" --type merge \
    -p '{"spec":{"instances":2}}'
kubectl wait --for=condition=Ready \
    keycloaks.k8s.keycloak.org/"$KC_CR" -n "$NAMESPACE" --timeout=300s

echo "=== Step 7: Verify /lb-check ==="
echo "Verify /lb-check returns 200, then add the site back to the load balancer."
echo ""
echo "=== Recovery complete ==="
