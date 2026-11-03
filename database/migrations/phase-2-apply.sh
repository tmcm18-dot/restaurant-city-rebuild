#!/usr/bin/env bash
set -Eeuo pipefail

: "${DATABASE_URL:?DATABASE_URL must point to a disposable PostgreSQL database}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LOG_FILE="${PHASE2_VALIDATION_LOG:-$ROOT_DIR/phase-2-postgres-validation.log}"
mkdir -p "$(dirname "$LOG_FILE")"
: > "$LOG_FILE"

FILES=(
  database/schema/phase-2-content-model-v2.sql
  database/schema/phase-2-player-restaurant-state.sql
  database/schema/phase-2-economy-progression.sql
  database/schema/phase-2-mechanics-and-service.sql
  database/schema/phase-2-employees-customers-ai.sql
  database/schema/phase-2-inventory-procurement-consumption.sql
  database/schema/phase-2-items-layout-construction.sql
  database/schema/phase-2-client-server-communication.sql
  database/schema/phase-2-assets-packaging-delivery.sql
  database/schema/phase-2-ui-screens-navigation.sql
  database/schema/phase-2-audio-music-sound.sql
  database/schema/phase-2-localization-translations.sql
  database/schema/phase-2-events-promotions-temporal-content.sql
  database/schema/phase-2-social-systems.sql
  database/schema/phase-2-player-missions-objectives-achievements.sql
  database/schema/phase-2-simulation-lifecycle.sql
  database/schema/phase-2-customer-lifecycle-service-popularity.sql
  database/schema/phase-2-customer-feedback-complaints.sql
  database/schema/phase-2-customer-identity-repeat-visits.sql
  database/schema/phase-2-customer-acquisition-attraction.sql
  database/schema/phase-2-restaurant-capacity-queues-seating.sql
  database/schema/phase-2-table-management-group-seating-turnover.sql
  database/schema/phase-2-customer-bill-settlement-reconciliation.sql
  database/schema/phase-2-economy-analytics-balance.sql
  database/schema/phase-2-global-configuration-parameters.sql
  database/schema/phase-2-advanced-regionalization.sql
  database/schema/phase-2-security-account-protection-anti-abuse.sql
  database/schema/phase-2-player-telemetry-behavior-analytics.sql
  database/schema/phase-2-accessibility-performance-compatibility.sql
  database/schema/phase-2-backup-restore-disaster-recovery.sql
  database/schema/phase-2-observability-monitoring-diagnostics.sql
  database/schema/phase-2-observability-monitoring-incident-management.sql
  database/schema/phase-2-admin-game-operations.sql
  database/schema/phase-2-quality-assurance-testing-acceptance.sql
  database/schema/phase-2-release-deployment-client-updates.sql
  database/schema/phase-2-migrations-data-evolution.sql
)

run_sql() {
  local file="$1"
  if [[ ! -f "$ROOT_DIR/$file" ]]; then
    echo "ERROR: missing migration file: $file" | tee -a "$LOG_FILE"
    exit 1
  fi
  echo "===== APPLY $file =====" | tee -a "$LOG_FILE"
  psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -f "$ROOT_DIR/$file" 2>&1 | tee -a "$LOG_FILE"
}

for file in "${FILES[@]}"; do
  run_sql "$file"
done

run_sql database/schema/phase-2-integration-integrity-audit.sql
run_sql database/tests/phase-2-schema-smoke.sql

echo "PHASE_2_POSTGRES_VALIDATION=PASS" | tee -a "$LOG_FILE"
echo "MIGRATION_FILES_APPLIED=${#FILES[@]}" | tee -a "$LOG_FILE"
