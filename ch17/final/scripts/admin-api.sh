#!/bin/bash
# Admin REST API examples using the med-automation service account
# Created in Chapter 17 for CI/CD pipeline automation

set -euo pipefail

ADMIN_URL="https://keycloak.mediterranean.com"
CLIENT_ID="med-automation"
CLIENT_SECRET="${MED_AUTOMATION_SECRET}"

echo "=== Obtain admin token ==="
TOKEN=$(curl -s -X POST \
  "${ADMIN_URL}/realms/master/protocol/openid-connect/token" \
  --form-string "grant_type=client_credentials" \
  --form-string "client_id=${CLIENT_ID}" \
  --form-string "client_secret=${CLIENT_SECRET}" \
  | jq -r '.access_token')

echo "=== List clients in mediterranean-finance ==="
curl -s -X GET \
  "${ADMIN_URL}/admin/realms/mediterranean-finance/clients" \
  -H "Authorization: Bearer ${TOKEN}" \
  | jq '.[].clientId'

echo "=== List organizations in mediterranean ==="
curl -s -X GET \
  "${ADMIN_URL}/admin/realms/mediterranean/organizations" \
  -H "Authorization: Bearer ${TOKEN}" \
  | jq '.[].name'

echo "=== List members of Mediterranean Digital organization ==="
ORG_ID=$(curl -s -X GET \
  "${ADMIN_URL}/admin/realms/mediterranean/organizations?search=Mediterranean+Digital" \
  -H "Authorization: Bearer ${TOKEN}" \
  | jq -r '.[0].id')

curl -s -X GET \
  "${ADMIN_URL}/admin/realms/mediterranean/organizations/${ORG_ID}/members" \
  -H "Authorization: Bearer ${TOKEN}" \
  | jq '.[].username'

echo "=== Verify realm import status ==="
kubectl get keycloakrealmimports/finance-realm-import -n mediterranean-prod \
  -o go-template='{{range .status.conditions}}CONDITION: {{.type}}{{"\n"}}  STATUS: {{.status}}{{"\n"}}  MESSAGE: {{.message}}{{"\n"}}{{end}}'
