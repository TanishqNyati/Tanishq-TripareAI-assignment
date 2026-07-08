#!/bin/bash

set -e

BACKUP_FILE=$1

if [ -z "$BACKUP_FILE" ]; then
    echo "Usage:"
    echo "./restore.sh <backup-file.sql>"
    exit 1
fi

echo "Restoring database..."

cat "$BACKUP_FILE" | docker exec -i postgres psql \
    -U postgres \
    hotel_db

echo "----------------------------------------"
echo "Database restored successfully."
echo "----------------------------------------"