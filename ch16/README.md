# Chapter 16 - What If This Goes Down?

Single-cluster HA discovery, multi-site architecture with external Infinispan Server 15, deployment on two sites.

## starter/

Realm JSONs and Containerfile carried forward from ch15:
- `mediterranean-realm.json`
- `mediterranean-finance-realm.json`
- `mediterranean-insurance-realm.json`
- `Containerfile` - Image 26.8.2-4 (before multi-site feature)

## final/

Updated Containerfile and all Kubernetes resources for multi-site deployment:
- `Containerfile` - Image 26.8.2-5 (with --features=scripts,multi-site)
- `kubernetes/infinispan/credentials-secret.yaml` - Infinispan authentication credentials
- `kubernetes/infinispan/infinispan-cr.yaml` - Infinispan Server CR with cross-site config
- `kubernetes/infinispan/cache-actiontokens.yaml` - Cache CR for actionTokens
- `kubernetes/infinispan/cache-authenticationsessions.yaml` - Cache CR for authenticationSessions
- `kubernetes/infinispan/cache-loginfailures.yaml` - Cache CR for loginFailures
- `kubernetes/infinispan/cache-work.yaml` - Cache CR for work
- `kubernetes/keycloak/keycloak-cr-multisite.yaml` - Full Keycloak CR for multi-site
- `kubernetes/keycloak/remote-store-secret.yaml` - Secret for Keycloak-to-Infinispan auth
- `mediterranean-realm.json`
- `mediterranean-finance-realm.json`
- `mediterranean-insurance-realm.json`
