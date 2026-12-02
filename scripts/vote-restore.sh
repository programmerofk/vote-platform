#!/usr/bin/env bash
set -euo pipefail
TARGET="${1:-latest}"
KEY="/root/.ssh/id_backup"
DB="vote-db-1"

if [ "$TARGET" = "latest" ]; then
  TARGET=$(ssh -i "$KEY" vbackup@backup01 'ls -1 /srv/backups/vote | sort | tail -1')
fi

TMP=$(mktemp -d)
rsync -az -e "ssh -i $KEY" "vbackup@backup01:vote/$TARGET/" "$TMP/"
(cd "$TMP" && sha256sum -c SHA256SUMS)
gunzip -c "$TMP/db.sql.gz" | docker exec -i "$DB" psql -U postgres -d postgres
rm -rf "$TMP"
echo "Restored $TARGET"
