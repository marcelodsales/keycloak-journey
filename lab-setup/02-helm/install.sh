#!/usr/bin/env bash
set -euo pipefail

echo "=== Installing Helm ==="

if command -v helm &>/dev/null; then
  echo "Helm is already installed: $(helm version --short)"
  exit 0
fi

curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

echo "Helm installed: $(helm version --short)"
