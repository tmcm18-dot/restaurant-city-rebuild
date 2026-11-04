#!/usr/bin/env bash
set -Eeuo pipefail
: "${BACKUP_REMOTE:?BACKUP_REMOTE must be an rclone destination}"
: "${AGE_IDENTITY_FILE:?AGE_IDENTITY_FILE must point to the private age identity file}"
command -v rclone >/dev/null || { echo "rclone is required" >&2; exit 127; }
command -v age >/dev/null || { echo "age is required" >&2; exit 127; }
command -v sha256sum >/dev/null || { echo "sha256sum is required" >&2; exit 127; }
command -v pg_restore >/dev/null || { echo "pg_restore is required" >&2; exit 127; }
[[ -r "$AGE_IDENTITY_FILE" ]] || { echo "AGE_IDENTITY_FILE is not readable" >&2; exit 2; }
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/rc-verify-backup-XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT
if [[ -n "${BACKUP_TIMESTAMP:-}" ]]; then
  [[ "$BACKUP_TIMESTAMP" =~ ^[0-9]{8}T[0-9]{6}Z$ ]] || { echo "BACKUP_TIMESTAMP must use UTC YYYYMMDDTHHMMSSZ" >&2; exit 2; }
  NAME="restaurant-city-$BACKUP_TIMESTAMP.dump.age"
else
  NAME="$(rclone lsf --files-only "$BACKUP_REMOTE" | grep -E '^restaurant-city-[0-9]{8}T[0-9]{6}Z\.dump\.age$' | sort | tail -n 1)"
  [[ -n "$NAME" ]] || { echo "No timestamped encrypted backup found at $BACKUP_REMOTE" >&2; exit 1; }
fi
MANIFEST="$NAME.sha256"
rclone copyto "$BACKUP_REMOTE/$NAME" "$TMP_DIR/$NAME"
rclone copyto "$BACKUP_REMOTE/$MANIFEST" "$TMP_DIR/$MANIFEST"
(cd "$TMP_DIR" && sha256sum --check "$MANIFEST")
age --decrypt --identity "$AGE_IDENTITY_FILE" --output "$TMP_DIR/restore.dump" "$TMP_DIR/$NAME"
pg_restore --list "$TMP_DIR/restore.dump" >/dev/null
printf 'REMOTE_BACKUP_VERIFIED file=%s checksum=pass age=pass pg_restore_catalog=pass\n' "$NAME"
