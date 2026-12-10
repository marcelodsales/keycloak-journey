# Chapter 15 - Operational Governance

Configuration as Code, Admin REST API automation, upgrade strategies, and backup/recovery.

## starter/

Realm JSONs carried forward from ch14 (multi-realm architecture):
- `mediterranean-realm.json` - Holding realm with Organizations
- `mediterranean-finance-realm.json` - Finance realm
- `mediterranean-insurance-realm.json` - Insurance realm

## final/

Same realm JSONs plus operational resources created during the chapter:
- `kubernetes/keycloak-realm-import.yaml` - KeycloakRealmImport CR with placeholder support
- `scripts/realm-export.sh` - Realm export procedure (scale down, pod, copy, scale up)
- `scripts/admin-api.sh` - Admin REST API examples with service account
- `scripts/backup.sh` - pg_dump backup procedure
- `kubernetes/keycloak-cr-upgrade.yaml` - Keycloak CR with Auto update strategy
