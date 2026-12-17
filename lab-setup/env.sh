#!/usr/bin/env bash
# Shared environment variables for the Mediterranean Holdings lab.
# Source this file before running any install script.
# Adjust these values to match your environment.

# --- Network ---
# IP address of the VM where K3s runs.
# All DNS entries and Ingress routes point to this address.
export LAB_VM_IP="10.211.55.39"

# Base domain for all services.
# A wildcard DNS entry (*.DOMAIN -> LAB_VM_IP) is required.
export LAB_DOMAIN="mediterranean.com"

# --- PKI ---
export LAB_CA_SUBJECT_CN="Mediterranean Holdings Root CA"
export LAB_CA_SUBJECT_O="Mediterranean Holdings"
export LAB_CA_SUBJECT_OU="Platform Engineering"
export LAB_CA_VALIDITY_DAYS=3650

# --- Passwords ---
export LAB_ADMIN_PASSWORD="s3cur3P@ss"
export LAB_DB_PASSWORD="keycloak-db-password"
export LAB_AD_USER_PASSWORD="password123"

# --- Keycloak ---
export LAB_KEYCLOAK_VERSION="26.8.2"
export LAB_KEYCLOAK_IMAGE="quay.io/keycloak/keycloak:${LAB_KEYCLOAK_VERSION}"
export LAB_KEYCLOAK_HOSTNAME="keycloak-dev.${LAB_DOMAIN}"
export LAB_KEYCLOAK_NAMESPACE="mediterranean-dev"

# --- Samba AD ---
export LAB_AD_REALM="MEDITERRANEAN.INTERNAL"
export LAB_AD_DOMAIN="MEDITERRANEAN"
export LAB_AD_NAMESPACE="active-directory"

# --- Monitoring ---
export LAB_GRAFANA_HOSTNAME="grafana-dev.${LAB_DOMAIN}"
export LAB_MONITORING_NAMESPACE="monitoring"

# --- Headlamp ---
export LAB_HEADLAMP_HOSTNAME="headlamp.${LAB_DOMAIN}"
export LAB_HEADLAMP_NAMESPACE="headlamp"

# --- Versions ---
export LAB_K3S_CHANNEL="stable"
export LAB_CERT_MANAGER_VERSION="v1.17.1"
export LAB_HEADLAMP_VERSION="0.46.0"

# --- Derived (do not change) ---
export LAB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
