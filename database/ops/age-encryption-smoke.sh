#!/usr/bin/env bash
set -Eeuo pipefail
command -v age >/dev/null || { echo "age is required" >&2; exit 127; }
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/rc-age-smoke-XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT
age-keygen -o "$TMP_DIR/identity.txt" 2>"$TMP_DIR/keygen.log"
RECIPIENT="$(awk '/^# public key:/{print $4}' "$TMP_DIR/identity.txt")"
printf 'restaurant-city-backup-integrity-test\n' > "$TMP_DIR/plain"
age --recipient "$RECIPIENT" --output "$TMP_DIR/encrypted.age" "$TMP_DIR/plain"
age --decrypt --identity "$TMP_DIR/identity.txt" --output "$TMP_DIR/restored" "$TMP_DIR/encrypted.age"
cmp "$TMP_DIR/plain" "$TMP_DIR/restored"
printf 'AGE_ENCRYPTION_ROUNDTRIP_PASS\n'
