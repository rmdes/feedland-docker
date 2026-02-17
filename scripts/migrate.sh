#!/usr/bin/env sh
set -eu

# Applies a SQL migration file to the FeedLand database.
# Usage: ./scripts/migrate.sh path/to/migration.sql

if [ $# -lt 1 ]; then
  echo "Usage: $0 <migration.sql>"
  echo ""
  echo "Applies a SQL file to the FeedLand MySQL database."
  echo ""
  echo "To get the latest schema changes, check:"
  echo "  https://github.com/scripting/feedlandInstall/blob/main/docs/worknotes.md"
  exit 1
fi

SQL_FILE="$1"

if [ ! -f "$SQL_FILE" ]; then
  echo "Error: File not found: ${SQL_FILE}" >&2
  exit 1
fi

# Load .env for database credentials
if [ -f .env ]; then
  set -a
  . ./.env
  set +a
fi

: "${MYSQL_DATABASE:=feedland}"
: "${MYSQL_ROOT_PASSWORD:?MYSQL_ROOT_PASSWORD required (set in .env)}"

CONTAINER="feedland-mysql"

echo "=== Current table structure ==="
docker compose exec -T mysql \
  mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${MYSQL_DATABASE}" \
  -e "SHOW TABLES;"

echo ""
echo "=== Applying: ${SQL_FILE} ==="
docker compose exec -T mysql \
  mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${MYSQL_DATABASE}" \
  < "$SQL_FILE"

echo ""
echo "=== Updated table structure ==="
docker compose exec -T mysql \
  mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" "${MYSQL_DATABASE}" \
  -e "SHOW TABLES;"

echo ""
echo "Migration applied successfully."
