#!/usr/bin/env bash
set -Eeuo pipefail
: "${BACKUP_REMOTE:?BACKUP_REMOTE must be an rclone destination}"
RETENTION_DAYS="${RETENTION_DAYS:-30}"
RETENTION_APPLY="${RETENTION_APPLY:-false}"
[[ "$RETENTION_DAYS" =~ ^[1-9][0-9]*$ ]] || { echo "RETENTION_DAYS must be a positive integer" >&2; exit 2; }
[[ "$RETENTION_APPLY" == "true" || "$RETENTION_APPLY" == "false" ]] || { echo "RETENTION_APPLY must be true or false" >&2; exit 2; }
command -v rclone >/dev/null || { echo "rclone is required" >&2; exit 127; }
command -v date >/dev/null || { echo "date is required" >&2; exit 127; }
CUTOFF="$(date -u -d "$RETENTION_DAYS days ago" +%Y%m%dT%H%M%SZ)"
mapfile -t FILES < <(rclone lsf --files-only "$BACKUP_REMOTE")
declare -A PRESENT=()
for file in "${FILES[@]}"; do PRESENT["$file"]=1; done
DELETED=0
CANDIDATES=0
for file in "${FILES[@]}"; do
  [[ "$file" =~ ^restaurant-city-([0-9]{8}T[0-9]{6}Z)\.dump\.age$ ]] || continue
  stamp="${BASH_REMATCH[1]}"
  [[ "$stamp" < "$CUTOFF" ]] || continue
  manifest="$file.sha256"
  if [[ -z "${PRESENT[$manifest]+x}" ]]; then
    echo "SKIP orphaned_backup_without_manifest=$file" >&2
    continue
  fi
  CANDIDATES=$((CANDIDATES + 1))
  if [[ "$RETENTION_APPLY" == "true" ]]; then
    rclone deletefile "$BACKUP_REMOTE/$manifest"
    rclone deletefile "$BACKUP_REMOTE/$file"
    DELETED=$((DELETED + 1))
    printf 'DELETED backup=%s manifest=%s\n' "$file" "$manifest"
  else
    printf 'DRY_RUN would_delete_backup=%s manifest=%s\n' "$file" "$manifest"
  fi
done
printf 'RETENTION_SUMMARY cutoff_utc=%s candidates=%s deleted=%s apply=%s\n' "$CUTOFF" "$CANDIDATES" "$DELETED" "$RETENTION_APPLY"
