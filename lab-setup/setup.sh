#!/usr/bin/env bash
set -euo pipefail

# Mediterranean Holdings Lab Environment
# Run this script on a fresh Ubuntu VM to set up the full lab.
# Edit env.sh first to adjust IP, domain, and passwords.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=============================================="
echo "  Mediterranean Holdings Lab Setup"
echo "=============================================="
echo ""
echo "This script installs and configures:"
echo "  1.  K3s (single-node Kubernetes)"
echo "  2.  Helm"
echo "  3.  ingress-nginx (with ssl-passthrough)"
echo "  4.  DNS (dnsmasq wildcard)"
echo "  5.  PKI (corporate CA)"
echo "  6.  cert-manager + ClusterIssuer"
echo "  7.  Headlamp (Kubernetes dashboard)"
echo "  8.  Prometheus + Grafana (monitoring)"
echo "  9.  Samba AD (Active Directory)"
echo "  10. Keycloak Operator (via OLM)"
echo "  11. Keycloak (dev environment)"
echo ""
echo "Configuration: ${SCRIPT_DIR}/env.sh"
echo ""

STEPS=(
  "01-k3s/install.sh"
  "02-helm/install.sh"
  "03-ingress-nginx/install.sh"
  "04-dns/install.sh"
  "05-pki/generate-ca.sh"
  "06-cert-manager/install.sh"
  "07-headlamp/install.sh"
  "08-monitoring/install.sh"
  "09-samba-ad/install.sh"
  "10-keycloak-operator/install.sh"
  "11-keycloak/install.sh"
)

for step in "${STEPS[@]}"; do
  echo ""
  echo "----------------------------------------------"
  bash "${SCRIPT_DIR}/${step}"
  echo "----------------------------------------------"
done

echo ""
echo "=============================================="
echo "  Lab setup complete!"
echo "=============================================="
echo ""
echo "Services:"
source "${SCRIPT_DIR}/env.sh"
echo "  Keycloak:  https://${LAB_KEYCLOAK_HOSTNAME}"
echo "  Grafana:   https://${LAB_GRAFANA_HOSTNAME}"
echo "  Headlamp:  https://${LAB_HEADLAMP_HOSTNAME}"
echo ""
echo "Remember to trust the CA on your workstation."
echo "See: 05-pki/generate-ca.sh output for instructions."
