#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../env.sh"

CA_DIR="${LAB_DIR}/05-pki/output"
CA_KEY="${CA_DIR}/ca.key"
CA_CRT="${CA_DIR}/ca.crt"

echo "=== Generating Corporate CA ==="

if [ -f "$CA_CRT" ] && [ -f "$CA_KEY" ]; then
  echo "CA files already exist in ${CA_DIR}. Skipping."
  echo "To regenerate, remove ca.key and ca.crt first."
  exit 0
fi

mkdir -p "$CA_DIR"

openssl req -x509 -new -nodes \
  -newkey rsa:4096 -sha256 \
  -days "${LAB_CA_VALIDITY_DAYS}" \
  -keyout "$CA_KEY" \
  -out "$CA_CRT" \
  -subj "/CN=${LAB_CA_SUBJECT_CN}/O=${LAB_CA_SUBJECT_O}/OU=${LAB_CA_SUBJECT_OU}" \
  -extensions v3_ca \
  -config "${LAB_DIR}/05-pki/openssl.cnf"

chmod 600 "$CA_KEY"
chmod 644 "$CA_CRT"

echo ""
echo "CA generated:"
echo "  Key:  $CA_KEY"
echo "  Cert: $CA_CRT"
echo ""
echo "Verify:"
openssl x509 -in "$CA_CRT" -noout -subject -dates
echo ""
echo "=== Trust the CA on your workstation ==="
echo ""
echo "macOS:"
echo "  sudo security add-trusted-cert -d -r trustRoot \\"
echo "    -k /Library/Keychains/System.keychain ${CA_CRT}"
echo ""
echo "Linux (Ubuntu/Debian):"
echo "  sudo cp ${CA_CRT} /usr/local/share/ca-certificates/mediterranean-ca.crt"
echo "  sudo update-ca-certificates"
echo ""
echo "Linux (Fedora/RHEL):"
echo "  sudo cp ${CA_CRT} /etc/pki/ca-trust/source/anchors/mediterranean-ca.crt"
echo "  sudo update-ca-trust"
echo ""
echo "Windows (PowerShell as Administrator):"
echo "  Import-Certificate -FilePath ${CA_CRT} -CertStoreLocation Cert:\\LocalMachine\\Root"
