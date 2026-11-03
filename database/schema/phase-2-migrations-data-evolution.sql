-- Restaurant City Rebuild
-- Phase 2 / Block 23: schema migrations, data evolution and compatibility.
-- Proposed reconstruction infrastructure; not historical Playfish database metadata.
-- Migration runners must execute controlled SQL/application code outside this metadata schema.

CREATE TABLE rc2.schema_components (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  component_key TEXT NOT NULL UNIQUE,
  component_name TEXT NOT NULL,
  component_type TEXT NOT NULL
    CHECK (component_type IN ('database','content','player_state','api_contract','configuration','asset_catalog','other')),
  current_version TEXT,
  component_status TEXT NOT NULL DEFAULT 'active'
    CHECK (component_status IN ('active','maintenance','retired')),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.schema_migration_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  migration_key TEXT NOT NULL UNIQUE,
  component_id BIGINT NOT NULL REFERENCES rc2.schema_components(id) ON DELETE RESTRICT,
  version_from TEXT,
  version_to TEXT NOT NULL,
  migration_kind TEXT NOT NULL
    CHECK (migration_kind IN ('schema','data','content','index','compatibility','repair','other')),
  execution_mode TEXT NOT NULL DEFAULT 'transactional'
    CHECK (execution_mode IN ('transactional','non_transactional','expand_contract','manual')),
  checksum CHAR(64) NOT NULL,
  description TEXT NOT NULL,
  script_reference TEXT NOT NULL,
  is_reversible BOOLEAN NOT NULL DEFAULT false,
  rollback_reference TEXT,
  destructive_change BOOLEAN NOT NULL DEFAULT false,
  minimum_app_version TEXT,
  maximum_app_version TEXT,
  migration_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (migration_status IN ('draft','reviewed','approved','deprecated','retired')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (version_from IS NULL OR version_from <> version_to),
  CHECK (is_reversible = false OR rollback_reference IS NOT NULL)
);

CREATE TABLE rc2.schema_migration_dependencies (
  migration_id BIGINT NOT NULL REFERENCES rc2.schema_migration_definitions(id) ON DELETE CASCADE,
  depends_on_migration_id BIGINT NOT NULL REFERENCES rc2.schema_migration_definitions(id) ON DELETE RESTRICT,
  dependency_type TEXT NOT NULL DEFAULT 'required'
    CHECK (dependency_type IN ('required','optional','ordering')),
  PRIMARY KEY(migration_id, depends_on_migration_id),
  CHECK (migration_id <> depends_on_migration_id)
);

CREATE TABLE rc2.schema_migration_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  migration_id BIGINT NOT NULL REFERENCES rc2.schema_migration_definitions(id) ON DELETE RESTRICT,
  environment_key TEXT NOT NULL,
  deployment_key TEXT,
  run_status TEXT NOT NULL DEFAULT 'queued'
    CHECK (run_status IN ('queued','preflight','running','succeeded','failed','cancelled','rolled_back','needs_repair')),
  execution_mode TEXT NOT NULL,
  started_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  source_version TEXT,
  target_version TEXT NOT NULL,
  applied_checksum CHAR(64),
  error_summary TEXT,
  execution_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE INDEX idx_schema_migration_runs_status
  ON rc2.schema_migration_runs(environment_key, run_status, started_at DESC);

CREATE TABLE rc2.schema_migration_step_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  migration_run_id BIGINT NOT NULL REFERENCES rc2.schema_migration_runs(id) ON DELETE CASCADE,
  step_key TEXT NOT NULL,
  step_order INTEGER NOT NULL CHECK (step_order >= 0),
  step_kind TEXT NOT NULL
    CHECK (step_kind IN ('precheck','ddl','backfill','transform','index_build','verification','cleanup','manual')),
  step_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (step_status IN ('pending','running','succeeded','failed','skipped','rolled_back')),
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  rows_read BIGINT CHECK (rows_read IS NULL OR rows_read >= 0),
  rows_written BIGINT CHECK (rows_written IS NULL OR rows_written >= 0),
  checkpoint_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  error_detail TEXT,
  UNIQUE(migration_run_id, step_key),
  UNIQUE(migration_run_id, step_order),
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE TABLE rc2.schema_migration_checks (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  migration_run_id BIGINT NOT NULL REFERENCES rc2.schema_migration_runs(id) ON DELETE CASCADE,
  check_key TEXT NOT NULL,
  check_phase TEXT NOT NULL
    CHECK (check_phase IN ('preflight','postflight','rollback','reconciliation')),
  check_status TEXT NOT NULL
    CHECK (check_status IN ('passed','failed','warning','not_run')),
  expected_result JSONB,
  actual_result JSONB,
  checked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  details TEXT,
  UNIQUE(migration_run_id, check_key, check_phase)
);

CREATE TABLE rc2.data_compatibility_rules (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  component_id BIGINT NOT NULL REFERENCES rc2.schema_components(id) ON DELETE CASCADE,
  source_version TEXT NOT NULL,
  target_version TEXT NOT NULL,
  compatibility_type TEXT NOT NULL
    CHECK (compatibility_type IN ('backward','forward','bidirectional','read_only','migration_required','unsupported')),
  rule_status TEXT NOT NULL DEFAULT 'proposed'
    CHECK (rule_status IN ('proposed','verified','rejected','retired')),
  rule_definition JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  verified_at TIMESTAMPTZ,
  UNIQUE(component_id, source_version, target_version, compatibility_type)
);

CREATE TABLE rc2.data_import_batches (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  batch_key TEXT NOT NULL UNIQUE,
  source_id BIGINT REFERENCES rc2.sources(id) ON DELETE SET NULL,
  source_description TEXT NOT NULL,
  source_format TEXT NOT NULL
    CHECK (source_format IN ('csv','json','xml','sql','binary_metadata','manual','other')),
  source_checksum CHAR(64),
  target_component_id BIGINT REFERENCES rc2.schema_components(id) ON DELETE SET NULL,
  target_version TEXT,
  import_status TEXT NOT NULL DEFAULT 'staged'
    CHECK (import_status IN ('staged','inspected','mapped','validated','approved','importing',
      'completed','failed','quarantined','cancelled')),
  rights_status TEXT NOT NULL DEFAULT 'unknown'
    CHECK (rights_status IN ('authorized','public_domain','permission_required','restricted','unknown','not_applicable')),
  created_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  validated_at TIMESTAMPTZ,
  approved_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  approved_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  import_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (approved_at IS NULL OR (validated_at IS NOT NULL AND approved_at >= validated_at)),
  CHECK (completed_at IS NULL OR completed_at >= created_at)
);

CREATE TABLE rc2.data_import_mapping_rules (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  batch_id BIGINT NOT NULL REFERENCES rc2.data_import_batches(id) ON DELETE CASCADE,
  source_field TEXT NOT NULL,
  target_entity TEXT NOT NULL,
  target_field TEXT NOT NULL,
  transform_key TEXT,
  null_policy TEXT NOT NULL DEFAULT 'reject'
    CHECK (null_policy IN ('reject','allow','default','quarantine')),
  mapping_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (mapping_status IN ('draft','validated','approved','disabled')),
  mapping_notes TEXT,
  UNIQUE(batch_id, source_field, target_entity, target_field)
);

CREATE TABLE rc2.data_import_records (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  batch_id BIGINT NOT NULL REFERENCES rc2.data_import_batches(id) ON DELETE CASCADE,
  source_record_key TEXT,
  source_locator TEXT,
  source_record_hash CHAR(64),
  target_entity TEXT,
  target_record_key TEXT,
  record_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (record_status IN ('pending','validated','imported','duplicate','rejected','quarantined','failed')),
  validation_errors JSONB NOT NULL DEFAULT '[]'::jsonb,
  transformed_preview JSONB,
  imported_at TIMESTAMPTZ,
  UNIQUE(batch_id, source_record_key)
);

CREATE INDEX idx_data_import_records_batch_status
  ON rc2.data_import_records(batch_id, record_status);

CREATE TABLE rc2.data_reconciliation_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  migration_run_id BIGINT REFERENCES rc2.schema_migration_runs(id) ON DELETE SET NULL,
  import_batch_id BIGINT REFERENCES rc2.data_import_batches(id) ON DELETE SET NULL,
  reconciliation_key TEXT NOT NULL,
  reconciliation_status TEXT NOT NULL
    CHECK (reconciliation_status IN ('passed','warning','failed','needs_review')),
  source_totals JSONB NOT NULL DEFAULT '{}'::jsonb,
  target_totals JSONB NOT NULL DEFAULT '{}'::jsonb,
  discrepancy_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  executed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  executed_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  CHECK (migration_run_id IS NOT NULL OR import_batch_id IS NOT NULL)
);

-- Migration and import invariants:
-- 1. A migration runner verifies checksum, dependencies, source version and environment before execution.
-- 2. Never run the same migration twice in one environment unless explicitly designed as resumable.
-- 3. Transactional migrations use one transaction; non-transactional operations require checkpoints
--    and documented recovery. Do not assume every DDL operation is transaction-safe.
-- 4. Prefer expand -> backfill -> validate -> switch reads/writes -> contract for zero/low downtime.
-- 5. Backfills are idempotent, chunked, observable and restartable from a durable checkpoint.
-- 6. Destructive changes require a verified backup/restore point, approval and rollback/recovery plan.
-- 7. Do not delete player state or rewrite wallet/inventory ledgers during schema migrations.
-- 8. Imports preserve source locator, checksum, rights status, mapping and per-record provenance.
-- 9. Unknown, malformed, duplicate or unauthorized records are quarantined, not silently discarded.
-- 10. Reconcile player counts, balances, inventory, unlocks and content references before acceptance.
-- 11. Historical import must not treat community-derived data as official without evidence classification.
-- 12. This metadata schema does not execute migrations; validate DDL and runner behavior in PostgreSQL.
