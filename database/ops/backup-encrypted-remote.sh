#!/usr/bin/env bash
set -Eeuo pipefail
: "${DATABASE_URL:?DATABASE_URL must reference the source database}"
: "${AGE_RECIPIENT:?AGE_RECIPIENT must contain an age public recipient}"
: "${BACKUP_REMOTE:?BACKUP_REMOTE must be an rclone destination, e.g. s3:bucket/restaurant-city}"
command -v pg_dump >/dev/null || { echo "pg_dump is required" >&2; exit 127; }
command -v age >/dev/null || { echo "age is required" >&2; exit 127; }
command -v rclone >/dev/null || { echo "rclone is required" >&2; exit 127; }
command -v sha256sum >/dev/null || { echo "sha256sum is required" >&2; exit 127; }

STAMP="${BACKUP_TIMESTAMP:-$(date -u +%Y%m%dT%H%M%SZ)}"
[[ "$STAMP" =~ ^[0-9]{8}T[0-9]{6}Z$ ]] || { echo "BACKUP_TIMESTAMP must use UTC YYYYMMDDTHHMMSSZ" >&2; exit 2; }
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/rc-backup-XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT
DUMP="$TMP_DIR/restaurant-city-$STAMP.dump"
ENCRYPTED="$TMP_DIR/restaurant-city-$STAMP.dump.age"
MANIFEST="$TMP_DIR/restaurant-city-$STAMP.dump.age.sha256"

pg_dump --format=custom --no-owner --no-acl --file "$DUMP" "$DATABASE_URL"
age --recipient "$AGE_RECIPIENT" --output "$ENCRYPTED" "$DUMP"
(
 cd "$TMP_DIR"
 sha256sum "$(basename "$ENCRYPTED")" > "$(basename "$MANIFEST")"
)
rclone copyto "$ENCRYPTED" "$BACKUP_REMOTE/$(basename "$ENCRYPTED")"
rclone copyto "$MANIFEST" "$BACKUP_REMOTE/$(basename "$MANIFEST")"
rclone check "$TMP_DIR" "$BACKUP_REMOTE" --include "restaurant-city-$STAMP.dump.age" --include "restaurant-city-$STAMP.dump.age.sha256"
printf 'ENCRYPTED_BACKUP_UPLOADED file=%s remote=%s/%s\n' "$(basename "$ENCRYPTED")" "$BACKUP_REMOTE" "$(basename "$ENCRYPTED")"
