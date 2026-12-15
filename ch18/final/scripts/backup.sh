#!/bin/bash
# PostgreSQL backup procedure for Keycloak
# Daily pg_dump to encrypted storage, 30-day retention

set -euo pipefail

DB_HOST="postgresql-prod.mediterranean-prod.svc.cluster.local"
DB_USER="keycloak"
DB_NAME="keycloak"
BACKUP_DIR="/backups/keycloak"
RETENTION_DAYS=30

TIMESTAMP=$(date +%Y%m%d-%H%M)
BACKUP_FILE="${BACKUP_DIR}/keycloak-${TIMESTAMP}.dump"

mkdir -p "$BACKUP_DIR"

echo "=== Starting backup at $(date) ==="
pg_dump -h "$DB_HOST" \
    -U "$DB_USER" \
    -d "$DB_NAME" \
    -Fc \
    -f "$BACKUP_FILE"

echo "=== Backup complete: $BACKUP_FILE ==="
ls -lh "$BACKUP_FILE"

echo "=== Cleaning backups older than ${RETENTION_DAYS} days ==="
find "$BACKUP_DIR" -name "keycloak-*.dump" -mtime +${RETENTION_DAYS} -delete

echo "=== Current backups ==="
ls -lht "$BACKUP_DIR"/keycloak-*.dump | head -10
