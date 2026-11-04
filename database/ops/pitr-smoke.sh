#!/usr/bin/env bash
set -Eeuo pipefail

command -v docker >/dev/null || { echo "docker is required" >&2; exit 2; }
ROOT="$(mktemp -d "${TMPDIR:-/tmp}/rc-pitr-XXXXXX")"
SOURCE="rc-pitr-source-$$"
RESTORE="rc-pitr-restore-$$"
cleanup() {
  status=$?
  if (( status != 0 )); then
    echo "PITR smoke test failed; source container logs:" >&2
    docker logs "$SOURCE" >&2 2>/dev/null || true
    echo "PITR restore container logs:" >&2
    docker logs "$RESTORE" >&2 2>/dev/null || true
  fi
  docker rm -f "$SOURCE" "$RESTORE" >/dev/null 2>&1 || true
  rm -rf "$ROOT"
  return "$status"
}
trap cleanup EXIT

mkdir -p "$ROOT/wal" "$ROOT/base" "$ROOT/restore"
chmod 0777 "$ROOT/wal" "$ROOT/base"
docker run -d --name "$SOURCE" \
  -e POSTGRES_PASSWORD=pitr_test \
  -v "$ROOT/wal:/wal" \
  -v "$ROOT/base:/backup" \
  postgres:16 \
  -c wal_level=replica \
  -c archive_mode=on \
  -c archive_timeout=1 \
  -c "archive_command='test ! -f /wal/%f && cp %p /wal/%f'" >/dev/null

for _ in $(seq 1 60); do
  if docker exec "$SOURCE" pg_isready -U postgres >/dev/null 2>&1; then break; fi
  sleep 1
done
docker exec "$SOURCE" pg_isready -U postgres >/dev/null

echo "PITR: creating base backup"\ndocker exec -u postgres -e PGPASSWORD=pitr_test "$SOURCE" pg_basebackup -h 127.0.0.1 -U postgres -D /backup -X stream -c fast
docker exec "$SOURCE" psql -U postgres -v ON_ERROR_STOP=1 -c "CREATE TABLE pitr_probe (event text PRIMARY KEY)"
docker exec "$SOURCE" psql -U postgres -v ON_ERROR_STOP=1 -c "INSERT INTO pitr_probe VALUES ('before_target')"
TARGET="$(docker exec "$SOURCE" psql -U postgres -X -A -t -c "SELECT to_char(clock_timestamp() AT TIME ZONE 'UTC', 'YYYY-MM-DD HH24:MI:SS.US')")"
sleep 2
docker exec "$SOURCE" psql -U postgres -v ON_ERROR_STOP=1 -c "INSERT INTO pitr_probe VALUES ('after_target')"
ARCHIVED_BEFORE="$(docker exec "$SOURCE" psql -U postgres -X -A -t -c "SELECT archived_count FROM pg_stat_archiver" | tr -d '[:space:]')"
docker exec "$SOURCE" psql -U postgres -v ON_ERROR_STOP=1 -c "SELECT pg_switch_wal()"

ARCHIVED=0
for _ in $(seq 1 60); do
  ARCHIVED="$(docker exec "$SOURCE" psql -U postgres -X -A -t -c "SELECT archived_count FROM pg_stat_archiver" | tr -d '[:space:]')"
  [[ "${ARCHIVED:-0}" =~ ^[0-9]+$ ]] && (( ARCHIVED > ARCHIVED_BEFORE )) && break
  sleep 1
done
if [[ ! "${ARCHIVED:-0}" =~ ^[0-9]+$ ]] || (( ARCHIVED < 1 )); then
  echo "WAL archive did not record a successful segment" >&2
  docker logs "$SOURCE" >&2
  exit 1
fi

echo "PITR: base backup and WAL archive ready; starting recovery"\ndocker rm -f "$SOURCE" >/dev/null
cp -a "$ROOT/base/." "$ROOT/restore/"
chown -R 999:999 "$ROOT/restore"
touch "$ROOT/restore/recovery.signal"
chown 999:999 "$ROOT/restore/recovery.signal"
cat >> "$ROOT/restore/postgresql.auto.conf" <<EOF
restore_command = 'cp /wal/%f %p'
recovery_target_time = '$TARGET'
recovery_target_inclusive = 'true'
recovery_target_action = 'promote'
EOF
chown 999:999 "$ROOT/restore/postgresql.auto.conf"

docker run -d --name "$RESTORE" \
  -e POSTGRES_PASSWORD=pitr_test \
  -v "$ROOT/restore:/var/lib/postgresql/data" \
  -v "$ROOT/wal:/wal:ro" \
  postgres:16 >/dev/null

READY=0
for _ in $(seq 1 90); do
  if docker exec "$RESTORE" pg_isready -U postgres >/dev/null 2>&1; then READY=1; break; fi
  if [[ "$(docker inspect -f '{{.State.Running}}' "$RESTORE" 2>/dev/null || true)" != "true" ]]; then break; fi
  sleep 1
done
if (( READY == 0 )); then
  docker logs "$RESTORE" >&2
  echo "PITR restore did not become ready" >&2
  exit 1
fi

BEFORE="$(docker exec "$RESTORE" psql -U postgres -X -A -t -c "SELECT count(*) FROM pitr_probe WHERE event='before_target'" | tr -d '[:space:]')"
AFTER="$(docker exec "$RESTORE" psql -U postgres -X -A -t -c "SELECT count(*) FROM pitr_probe WHERE event='after_target'" | tr -d '[:space:]')"
if [[ "$BEFORE" != "1" || "$AFTER" != "0" ]]; then
  echo "PITR assertion failed before_target=$BEFORE after_target=$AFTER target=$TARGET" >&2
  docker logs "$RESTORE" >&2
  exit 1
fi
printf 'PITR_PASS target_utc=%s before_target=%s after_target=%s archived_segments=%s\n' "$TARGET" "$BEFORE" "$AFTER" "$ARCHIVED"
