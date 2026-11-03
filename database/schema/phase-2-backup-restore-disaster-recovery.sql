-- Restaurant City Rebuild
-- Phase 2 / Block 18: backup, restore and disaster recovery metadata.
-- This schema records backup operations and recovery evidence; it does not perform backups itself.

CREATE TABLE rc2.backup_policies (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  policy_key TEXT NOT NULL UNIQUE,
  policy_name TEXT NOT NULL,
  backup_scope TEXT NOT NULL
    CHECK (backup_scope IN ('database_full','database_incremental','player_state',
      'restaurant_state','simulation_state','asset_metadata','configuration','other')),
  backup_method TEXT NOT NULL
    CHECK (backup_method IN ('physical','logical','snapshot','point_in_time','export','application_snapshot','other')),
  schedule_definition JSONB NOT NULL DEFAULT '{}'::jsonb,
  retention_definition JSONB NOT NULL DEFAULT '{}'::jsonb,
  encryption_required BOOLEAN NOT NULL DEFAULT true,
  offsite_copy_required BOOLEAN NOT NULL DEFAULT true,
  policy_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (policy_status IN ('draft','active','paused','retired')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.backup_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  backup_policy_id BIGINT NOT NULL REFERENCES rc2.backup_policies(id) ON DELETE RESTRICT,
  run_key TEXT NOT NULL UNIQUE,
  backup_method TEXT NOT NULL,
  run_status TEXT NOT NULL DEFAULT 'queued'
    CHECK (run_status IN ('queued','running','succeeded','partial','failed','cancelled','verification_failed')),
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  source_database_ref TEXT,
  source_environment TEXT,
  source_consistency_marker TEXT,
  source_wal_position TEXT,
  source_transaction_marker TEXT,
  error_code TEXT,
  error_summary TEXT,
  run_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE TABLE rc2.backup_artifacts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  backup_run_id BIGINT NOT NULL REFERENCES rc2.backup_runs(id) ON DELETE CASCADE,
  artifact_key TEXT NOT NULL UNIQUE,
  artifact_type TEXT NOT NULL
    CHECK (artifact_type IN ('database_image','logical_dump','wal_segment','player_export',
      'restaurant_export','simulation_snapshot','manifest','checksum_file','other')),
  storage_provider TEXT,
  storage_object_reference TEXT,
  storage_region TEXT,
  byte_size BIGINT CHECK (byte_size IS NULL OR byte_size >= 0),
  checksum_algorithm TEXT,
  checksum_value TEXT,
  encryption_method TEXT,
  encryption_key_reference TEXT,
  artifact_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (artifact_status IN ('pending','available','verified','corrupt','deleted','unavailable')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  verified_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  artifact_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (verified_at IS NULL OR verified_at >= created_at),
  CHECK (expires_at IS NULL OR expires_at > created_at)
);

CREATE TABLE rc2.backup_scope_entries (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  backup_run_id BIGINT NOT NULL REFERENCES rc2.backup_runs(id) ON DELETE CASCADE,
  scope_type TEXT NOT NULL
    CHECK (scope_type IN ('all','player','restaurant','restaurant_session','table_group','asset_metadata','configuration')),
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE SET NULL,
  restaurant_session_id BIGINT REFERENCES rc2.restaurant_sessions(id) ON DELETE SET NULL,
  scope_key TEXT,
  record_count BIGINT CHECK (record_count IS NULL OR record_count >= 0),
  lower_watermark TEXT,
  upper_watermark TEXT,
  scope_status TEXT NOT NULL DEFAULT 'included'
    CHECK (scope_status IN ('included','excluded','failed','partial')),
  scope_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (
    (scope_type = 'all') OR
    (scope_type = 'player' AND player_id IS NOT NULL) OR
    (scope_type = 'restaurant' AND restaurant_id IS NOT NULL) OR
    (scope_type = 'restaurant_session' AND restaurant_session_id IS NOT NULL) OR
    (scope_type IN ('table_group','asset_metadata','configuration'))
  )
);

CREATE TABLE rc2.restore_points (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restore_point_key TEXT NOT NULL UNIQUE,
  backup_run_id BIGINT REFERENCES rc2.backup_runs(id) ON DELETE RESTRICT,
  backup_artifact_id BIGINT REFERENCES rc2.backup_artifacts(id) ON DELETE RESTRICT,
  simulation_snapshot_id BIGINT REFERENCES rc2.simulation_state_snapshots(id) ON DELETE RESTRICT,
  restore_point_type TEXT NOT NULL
    CHECK (restore_point_type IN ('full_backup','incremental_backup','point_in_time',
      'player_snapshot','restaurant_snapshot','simulation_checkpoint','manual')),
  point_in_time TIMESTAMPTZ NOT NULL,
  consistency_status TEXT NOT NULL DEFAULT 'unverified'
    CHECK (consistency_status IN ('unverified','verified','inconsistent','rejected')),
  schema_version_key TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  point_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (num_nonnulls(backup_run_id, backup_artifact_id, simulation_snapshot_id) >= 1)
);

CREATE TABLE rc2.recovery_incidents (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  incident_key TEXT NOT NULL UNIQUE,
  incident_type TEXT NOT NULL
    CHECK (incident_type IN ('data_corruption','service_outage','operator_error',
      'security_event','failed_migration','storage_loss','simulation_failure','other')),
  incident_severity TEXT NOT NULL DEFAULT 'medium'
    CHECK (incident_severity IN ('low','medium','high','critical')),
  incident_status TEXT NOT NULL DEFAULT 'open'
    CHECK (incident_status IN ('open','investigating','recovering','monitoring','resolved','closed')),
  detected_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  recovery_started_at TIMESTAMPTZ,
  resolved_at TIMESTAMPTZ,
  impact_summary TEXT,
  root_cause_summary TEXT,
  incident_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (recovery_started_at IS NULL OR recovery_started_at >= detected_at),
  CHECK (resolved_at IS NULL OR resolved_at >= detected_at)
);

CREATE TABLE rc2.restore_jobs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  recovery_incident_id BIGINT REFERENCES rc2.recovery_incidents(id) ON DELETE SET NULL,
  restore_point_id BIGINT NOT NULL REFERENCES rc2.restore_points(id) ON DELETE RESTRICT,
  restore_key TEXT NOT NULL UNIQUE,
  restore_scope TEXT NOT NULL
    CHECK (restore_scope IN ('environment','database','player','restaurant','restaurant_session','simulation')),
  target_environment TEXT NOT NULL,
  target_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  target_restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE SET NULL,
  restore_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (restore_status IN ('planned','approved','running','validating','succeeded',
      'failed','rolled_back','cancelled')),
  requested_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  approved_at TIMESTAMPTZ,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  requested_by TEXT,
  approved_by TEXT,
  execution_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at)),
  CHECK (approved_at IS NULL OR approved_at >= requested_at),
  CHECK (
    (restore_scope NOT IN ('player','restaurant','restaurant_session','simulation'))
    OR target_player_id IS NOT NULL OR target_restaurant_id IS NOT NULL
  )
);

CREATE TABLE rc2.restore_validation_checks (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  check_key TEXT NOT NULL UNIQUE,
  check_name TEXT NOT NULL,
  check_category TEXT NOT NULL
    CHECK (check_category IN ('artifact_integrity','schema_compatibility','referential_integrity',
      'wallet_ledger','inventory_ledger','ownership','simulation_state','application_smoke_test','other')),
  check_definition JSONB NOT NULL DEFAULT '{}'::jsonb,
  is_required BOOLEAN NOT NULL DEFAULT true,
  check_status TEXT NOT NULL DEFAULT 'active'
    CHECK (check_status IN ('active','disabled','retired'))
);

CREATE TABLE rc2.restore_validation_results (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restore_job_id BIGINT NOT NULL REFERENCES rc2.restore_jobs(id) ON DELETE CASCADE,
  validation_check_id BIGINT NOT NULL REFERENCES rc2.restore_validation_checks(id) ON DELETE RESTRICT,
  result_status TEXT NOT NULL
    CHECK (result_status IN ('passed','failed','warning','skipped','blocked')),
  executed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  duration_ms BIGINT CHECK (duration_ms IS NULL OR duration_ms >= 0),
  observed_result JSONB NOT NULL DEFAULT '{}'::jsonb,
  failure_summary TEXT,
  UNIQUE(restore_job_id, validation_check_id)
);

CREATE TABLE rc2.recovery_drills (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  drill_key TEXT NOT NULL UNIQUE,
  restore_point_id BIGINT REFERENCES rc2.restore_points(id) ON DELETE RESTRICT,
  drill_scope TEXT NOT NULL
    CHECK (drill_scope IN ('full_environment','database','player','restaurant','simulation','artifact_only')),
  drill_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (drill_status IN ('planned','running','passed','failed','cancelled')),
  planned_at TIMESTAMPTZ,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  measured_recovery_time_seconds BIGINT CHECK (measured_recovery_time_seconds IS NULL OR measured_recovery_time_seconds >= 0),
  measured_data_loss_seconds BIGINT CHECK (measured_data_loss_seconds IS NULL OR measured_data_loss_seconds >= 0),
  findings JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE INDEX idx_backup_runs_policy_time
  ON rc2.backup_runs(backup_policy_id, started_at DESC);
CREATE INDEX idx_backup_artifacts_run_status
  ON rc2.backup_artifacts(backup_run_id, artifact_status);
CREATE INDEX idx_restore_points_time
  ON rc2.restore_points(point_in_time DESC, consistency_status);
CREATE INDEX idx_recovery_incidents_status_time
  ON rc2.recovery_incidents(incident_status, detected_at DESC);
CREATE INDEX idx_restore_jobs_status_time
  ON rc2.restore_jobs(restore_status, requested_at DESC);
CREATE INDEX idx_restore_validation_job
  ON rc2.restore_validation_results(restore_job_id, result_status);

-- Operational invariants requiring backup/restore tooling and application validation:
-- 1. Store artifacts outside the primary database failure domain; require encryption and access controls.
-- 2. Never store storage credentials or encryption keys in metadata; store secret-manager references only.
-- 3. A successful backup requires a consistent source marker, completed artifacts and checksum verification.
-- 4. Retention deletion must respect legal holds, incident preservation and dependency chains.
-- 5. Point-in-time recovery requires a verified base backup and an unbroken WAL/log sequence.
-- 6. Restore into an isolated target first; validate schema, ledgers, ownership and application behavior before cutover.
-- 7. Never overwrite production directly from an unverified restore job.
-- 8. Restore player/restaurant state with transactional consistency across wallets, inventory, purchases and rewards.
-- 9. Simulation snapshots/checkpoints are not substitutes for database backups.
-- 10. Recovery drills must record measured RTO/RPO; do not invent target values before service requirements are agreed.
-- 11. This schema records metadata only. Backup execution, encryption, storage, retention and restore are external operational tasks.
