#!/bin/bash
# postgres-backup.sh — PostgreSQL backup via Docker with Telegram notification
# Usage: TELEGRAM_TOKEN=xxx TELEGRAM_CHAT=yyy ./postgres-backup.sh
#
# What this does:
#   1. pg_dumpall inside each PostgreSQL Docker container
#   2. Streams dump out of container and gzip-compresses it
#   3. Validates dump size (rejects empty/corrupt dumps < 1KB)
#   4. Rotates backups older than RETENTION_DAYS
#   5. Reports success/failure to Telegram

set -uo pipefail

TELEGRAM_TOKEN="${TELEGRAM_TOKEN:?set TELEGRAM_TOKEN}"
TELEGRAM_CHAT="${TELEGRAM_CHAT:?set TELEGRAM_CHAT}"
BACKUP_DIR="${BACKUP_DIR:-/var/backups/postgres}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
DATE=$(date +%Y%m%d_%H%M%S)
LOG="${LOG:-/var/log/postgres-backup.log}"
ERRORS=0

# Containers to backup: "container_name:pg_user:label"
CONTAINERS=(
  "app-postgres:appuser:app"
  # Add more here, e.g. "analytics-postgres:analyticsuser:analytics"
)

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG"; }

send_tg() {
  curl -s -X POST "https://api.telegram.org/bot${TELEGRAM_TOKEN}/sendMessage" \
    -H 'Content-Type: application/json' \
    -d "{\"chat_id\":\"${TELEGRAM_CHAT}\",\"text\":\"$1\",\"parse_mode\":\"HTML\"}" > /dev/null
}

dump_container() {
  local CONTAINER="$1" PG_USER="$2" LABEL="$3"
  local DEST_FILE="${BACKUP_DIR}/${LABEL}_${DATE}.sql.gz"
  log "Dumping ${CONTAINER}..."
  if ! docker exec "$CONTAINER" pg_dumpall -U "$PG_USER" -f /tmp/pgdump_tmp.sql 2>/tmp/pgerr_${LABEL}.txt; then
    log "ERROR ${CONTAINER}: $(head -3 /tmp/pgerr_${LABEL}.txt)"
    return 1
  fi
  local INNER_SIZE
  INNER_SIZE=$(docker exec "$CONTAINER" wc -c < /tmp/pgdump_tmp.sql 2>/dev/null || echo 0)
  if [ "$INNER_SIZE" -lt 1024 ]; then
    log "ERROR ${CONTAINER}: dump too small (${INNER_SIZE} bytes)"
    docker exec "$CONTAINER" rm -f /tmp/pgdump_tmp.sql
    return 1
  fi
  docker cp "${CONTAINER}:/tmp/pgdump_tmp.sql" - | gzip > "$DEST_FILE"
  docker exec "$CONTAINER" rm -f /tmp/pgdump_tmp.sql
  local SZ
  SZ=$(du -sh "$DEST_FILE" | cut -f1)
  log "${CONTAINER} OK: ${SZ}"
  echo "$SZ"
}

log "=== PostgreSQL backup started ==="
mkdir -p "$BACKUP_DIR"
declare -A RESULTS

for ENTRY in "${CONTAINERS[@]}"; do
  IFS=':' read -r CONTAINER PG_USER LABEL <<< "$ENTRY"
  SIZE=$(dump_container "$CONTAINER" "$PG_USER" "$LABEL") || { ERRORS=$((ERRORS+1)); SIZE="FAILED"; }
  RESULTS["$LABEL"]="$SIZE"
done

log "Rotating backups older than ${RETENTION_DAYS} days..."
find "$BACKUP_DIR" -name "*.sql.gz" -mtime "+${RETENTION_DAYS}" -delete
REMAINING=$(find "$BACKUP_DIR" -name "*.sql.gz" 2>/dev/null | wc -l)

HOSTNAME=$(hostname)
BODY=""
for LABEL in "${!RESULTS[@]}"; do
  ICON=$( [ "${RESULTS[$LABEL]}" = "FAILED" ] && echo "X" || echo "OK" )
  BODY+="${ICON} ${LABEL}: ${RESULTS[$LABEL]} | "
done

if [ "$ERRORS" -eq 0 ]; then
  send_tg "Backup OK | ${HOSTNAME} | ${BODY}Files: ${REMAINING}"
else
  send_tg "Backup ERRORS (${ERRORS} failed) | ${HOSTNAME} | ${BODY}Log: ${LOG}"
fi

log "=== Backup finished. Errors: ${ERRORS} ==="
exit "$ERRORS"
