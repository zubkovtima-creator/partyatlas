#!/bin/bash
set -e
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR=/opt/partyatlas/backups
docker exec partyatlas-postgres pg_dump -U partyatlas partyatlas | gzip > "$BACKUP_DIR/db_$DATE.sql.gz"
find "$BACKUP_DIR" -name "db_*.sql.gz" -mtime +7 -delete
echo "Backup done: $BACKUP_DIR/db_$DATE.sql.gz"
