# Chapter 17 - Keeping It Alive

Multi-site operations: fencing, recovery, health checks, sizing, and upgrades.

## starter/

Complete multi-site deployment carried forward from ch16:
- `Containerfile` - Image 26.8.2-5 with multi-site feature
- `kubernetes/` - All Infinispan and Keycloak CRs from ch16
- Realm JSONs for all three realms

## final/

Same deployment resources plus operational scripts and configurations:
- `kubernetes/infinispan/take-offline-batch.yaml` - Infinispan Batch CR for automated fencing
- `kubernetes/keycloak/resource-limits.yaml` - Keycloak CR with sizing (CPU/memory requests and limits)
- `scripts/recovery.sh` - Step-by-step multi-site recovery procedure
- `scripts/health-check.sh` - Health check script for Keycloak and Infinispan
