#!/usr/bin/env bash
set -euo pipefail
LOG=/var/log/vote-backup.log
TS=$(date +%Y-%m-%d_%H%M%S)
TMP="/tmp/backup-$TS"
REMOTE="vbackup@backup01"
KEY="/root/.ssh/id_backup"
log() { echo "$(date '+%F %T') $*" >> "$LOG"; }

log "Start $TS"
mkdir -p "$TMP"
docker exec vote-db-1 pg_dump -U postgres -d postgres | gzip > "$TMP/db.sql.gz" || { log "pg_dump fail"; exit 1; }
(cd "$TMP" && sha256sum db.sql.gz > SHA256SUMS)
rsync -az -e "ssh -i $KEY" "$TMP/" "$REMOTE:vote/$TS/" || { log "rsync fail"; exit 1; }
rm -rf "$TMP"
log "End $TS OK"
