#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

echo "=== Configuring DNS (dnsmasq) ==="

if ! command -v dnsmasq &>/dev/null; then
  echo "Installing dnsmasq..."
  sudo apt-get update -qq && sudo apt-get install -y -qq dnsmasq
fi

CONF_FILE="/etc/dnsmasq.d/${LAB_DOMAIN}.conf"
if [ -f "$CONF_FILE" ]; then
  echo "dnsmasq config already exists at $CONF_FILE. Skipping."
else
  echo "Creating dnsmasq wildcard config..."
  sudo cp "${LAB_DIR}/04-dns/${LAB_DOMAIN}.conf" "$CONF_FILE"
  sudo sed -i "s|__LAB_VM_IP__|${LAB_VM_IP}|g" "$CONF_FILE"
  sudo systemctl restart dnsmasq
  echo "dnsmasq configured. Wildcard *.${LAB_DOMAIN} -> ${LAB_VM_IP}"
fi

echo ""
echo "=== Client-side DNS ==="
echo "Configure your workstation to resolve *.${LAB_DOMAIN} to ${LAB_VM_IP}."
echo ""
echo "macOS:"
echo "  sudo mkdir -p /etc/resolver"
echo "  echo 'nameserver ${LAB_VM_IP}' | sudo tee /etc/resolver/${LAB_DOMAIN}"
echo ""
echo "Linux (systemd-resolved):"
echo "  Add 'DNS=${LAB_VM_IP}' and 'Domains=~${LAB_DOMAIN}' to /etc/systemd/resolved.conf"
echo "  sudo systemctl restart systemd-resolved"
echo ""
echo "Windows (PowerShell as Administrator):"
echo "  Add-DnsClientNrptRule -Namespace '.${LAB_DOMAIN}' -NameServers '${LAB_VM_IP}'"
