# Mediterranean Holdings Lab Environment

Automated setup for the Kubernetes lab used throughout the book.
This creates a single-node K3s cluster with all supporting services needed
to follow the hands-on exercises.

## Prerequisites

- A virtual machine running **Ubuntu 24.04+ (LTS)** with:
  - 4 CPUs, 16 GB RAM, 60 GB disk (minimum)
  - A static IP accessible from your workstation
  - SSH access with key-based authentication
  - `sudo` with NOPASSWD configured
- `curl`, `openssl`, and `git` installed on the VM

Any hypervisor works: Parallels, VirtualBox, UTM, Multipass, VMware, or a
cloud VM (AWS, GCP, Azure). The only requirement is network reachability
between your workstation and the VM.

## Quick Start

1. SSH into your VM
2. Clone the book's code repository
3. Edit `env.sh` to set your VM's IP address
4. Run the setup:

```bash
cd lab-setup
vi env.sh              # Set LAB_VM_IP to your VM's IP
chmod +x setup.sh
bash setup.sh
```

## What Gets Installed

| Step | Component | Purpose |
|------|-----------|---------|
| 01 | K3s | Single-node Kubernetes (Traefik disabled) |
| 02 | Helm | Kubernetes package manager |
| 03 | ingress-nginx | Ingress controller with ssl-passthrough |
| 04 | dnsmasq | Wildcard DNS (`*.mediterranean.com`) |
| 05 | PKI | Corporate CA (RSA 4096, 10-year validity) |
| 06 | cert-manager | Automatic TLS certificate issuance |
| 07 | Headlamp | Kubernetes dashboard |
| 08 | Prometheus + Grafana | Monitoring and observability |
| 09 | Samba AD | Simulated Active Directory (LDAP) |
| 10 | Keycloak Operator | Operator Lifecycle Manager + Keycloak Operator |
| 11 | Keycloak | Keycloak instance with PostgreSQL |

## Services After Setup

| Service | URL | Credentials |
|---------|-----|-------------|
| Keycloak | `https://keycloak-dev.mediterranean.com` | admin / (auto-generated) |
| Grafana | `https://grafana-dev.mediterranean.com` | admin / s3cur3P@ss |
| Headlamp | `https://headlamp.mediterranean.com` | Bearer token |

## Client-Side DNS

Your workstation must resolve `*.mediterranean.com` to the VM's IP.

**macOS:**
```bash
sudo mkdir -p /etc/resolver
echo "nameserver <VM_IP>" | sudo tee /etc/resolver/mediterranean.com
```

**Linux (systemd-resolved):**
Add `DNS=<VM_IP>` and `Domains=~mediterranean.com` to `/etc/systemd/resolved.conf`,
then `sudo systemctl restart systemd-resolved`.

**Windows (PowerShell as Administrator):**
```powershell
Add-DnsClientNrptRule -Namespace ".mediterranean.com" -NameServers "<VM_IP>"
```

## Trusting the CA

After step 05, trust the generated CA on your workstation to avoid browser
TLS warnings. The `generate-ca.sh` script prints instructions for macOS,
Linux, and Windows.

## Running Individual Steps

Each step can be run independently:

```bash
bash 07-headlamp/install.sh
```

All scripts are idempotent: running them again skips already-installed components.

## Teardown

To remove all lab components (keeps K3s itself):

```bash
bash teardown.sh
```

To fully remove K3s:

```bash
/usr/local/bin/k3s-uninstall.sh
```

## Directory Structure

```
lab-setup/
├── env.sh                    # Shared configuration (edit this first)
├── setup.sh                  # Master setup script
├── teardown.sh               # Remove all components
├── 01-k3s/                   # K3s installation
├── 02-helm/                  # Helm installation
├── 03-ingress-nginx/         # ingress-nginx controller
├── 04-dns/                   # dnsmasq wildcard DNS
├── 05-pki/                   # Corporate CA generation
├── 06-cert-manager/          # cert-manager + ClusterIssuer
├── 07-headlamp/              # Kubernetes dashboard
├── 08-monitoring/            # Prometheus + Grafana
├── 09-samba-ad/              # Samba AD (Active Directory)
├── 10-keycloak-operator/     # OLM + Keycloak Operator
└── 11-keycloak/              # PostgreSQL + Keycloak CR
```
