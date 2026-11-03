#!/usr/bin/env bash
set -Eeuo pipefail
: "\${DATABASE_URL:?DATABASE_URL must point to a disposable PostgreSQL database}"
ROOT_DIR="$(cd "$(dirname "\${BASH_SOURCE[0]}")/../.." && pwd)"
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f "$ROOT_DIR/database/schema/phase-4-runtime-command-store.sql"
echo "PHASE4_RUNTIME_SCHEMA=PASS"
