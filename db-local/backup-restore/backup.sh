#!/bin/bash

set -e

BACKUP_DIR="../backups"
BACKUP_FILE="$BACKUP_DIR/hotel_db_backup_$(date +%Y%m%d_%H%M%S).sql"

mkdir -p "$BACKUP_DIR"

echo "Creating database backup..."

docker exec hotel-bookings-db pg_dump \
    -U appadmin \
    appdb > "$BACKUP_FILE"

echo "----------------------------------------"
echo "Backup completed successfully."
echo "Backup saved to:"
echo "$BACKUP_FILE"
echo "----------------------------------------"
