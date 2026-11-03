#!/usr/bin/env bash
set -Eeuo pipefail
: "${DATABASE_URL:?DATABASE_URL must reference the source database}"
: "${RESTORE_DATABASE_URL:?RESTORE_DATABASE_URL must reference an empty disposable restore database}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BACKUP_FILE="$(mktemp "${TMPDIR:-/tmp}/restaurant-city-rc2-XXXXXX.dump")"
trap 'rm -f "$BACKUP_FILE"' EXIT

pg_dump --format=custom --no-owner --no-acl --file "$BACKUP_FILE" "$DATABASE_URL"
pg_restore --exit-on-error --clean --if-exists --no-owner --no-acl --dbname "$RESTORE_DATABASE_URL" "$BACKUP_FILE"

QUERY="SELECT
 (SELECT count(*) FROM rc2.players)::text || '|' ||
 (SELECT count(*) FROM rc2.restaurants)::text || '|' ||
 (SELECT count(*) FROM rc2.reconstruction_sessions)::text || '|' ||
 (SELECT count(*) FROM rc2.runtime_domain_events)::text || '|' ||
 (SELECT count(*) FROM rc2.web_accounts)::text || '|' ||
 (SELECT count(*) FROM rc2.web_sessions)::text || '|' ||
 (SELECT count(*) FROM rc2.evidence_records)::text || '|' ||
 (SELECT count(*) FROM rc2.sources)::text || '|' ||
 (SELECT count(*) FROM pg_constraint WHERE connamespace='rc2'::regnamespace AND NOT convalidated)::text"
SOURCE_COUNTS="$(psql "$DATABASE_URL" -X -A -t -v ON_ERROR_STOP=1 -c "$QUERY" | tr -d '[:space:]')"
RESTORED_COUNTS="$(psql "$RESTORE_DATABASE_URL" -X -A -t -v ON_ERROR_STOP=1 -c "$QUERY" | tr -d '[:space:]')"
if [[ "$SOURCE_COUNTS" != "$RESTORED_COUNTS" ]]; then
  printf 'BACKUP_RESTORE_MISMATCH source=%s restored=%s\n' "$SOURCE_COUNTS" "$RESTORED_COUNTS" >&2
  exit 1
fi
printf 'BACKUP_RESTORE_PASS counts=%s\n' "$SOURCE_COUNTS"
