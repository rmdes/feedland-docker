#!/usr/bin/env sh
set -eu

# Backs up the FeedLand MySQL database using mysqldump.
# Stores compressed backups in ./backups/ and retains the last N.

BACKUP_DIR="./backups"
RETAIN=${RETAIN:-7}
TIMESTAMP=$(date +%Y-%m-%d_%H%M%S)
CONTAINER="feedland-mysql"

# Load .env for database credentials
if [ -f .env ]; then
  set -a
  . ./.env
  set +a
fi

: "${MYSQL_DATABASE:=feedland}"
: "${MYSQL_ROOT_PASSWORD:?MYSQL_ROOT_PASSWORD required (set in .env)}"

mkdir -p "$BACKUP_DIR"

BACKUP_FILE="${BACKUP_DIR}/feedland-${TIMESTAMP}.sql.gz"

echo "Backing up database '${MYSQL_DATABASE}' from container '${CONTAINER}'..."

docker compose exec -T mysql \
  mysqldump -uroot -p"${MYSQL_ROOT_PASSWORD}" \
  --single-transaction --routines --triggers \
  "${MYSQL_DATABASE}" \
  | gzip > "$BACKUP_FILE"

SIZE=$(ls -lh "$BACKUP_FILE" | awk '{print $5}')
echo "Backup written: ${BACKUP_FILE} (${SIZE})"

# Prune old backups
BACKUPS=$(ls -1t "${BACKUP_DIR}"/feedland-*.sql.gz 2>/dev/null | tail -n +$((RETAIN + 1)))
if [ -n "$BACKUPS" ]; then
  echo "Pruning backups older than last ${RETAIN}:"
  echo "$BACKUPS" | while read -r f; do
    echo "  Removing: $f"
    rm -f "$f"
  done
fi

echo "Done. ${RETAIN} most recent backups retained."
