-- Restaurant City Rebuild
-- Phase 2 / Block 25: deployment, client releases and update delivery.
-- Proposed reconstruction infrastructure; not a claim about Playfish's original deployment tooling.
-- Reuses game_versions, client_build_registrations, api_contract_versions, asset_packages,
-- asset_delivery_profiles, config_publications, schema_migration_runs, restore_points and QA.

CREATE TABLE rc2.release_channels (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  channel_key TEXT NOT NULL UNIQUE,
  channel_name TEXT NOT NULL,
  channel_type TEXT NOT NULL
    CHECK (channel_type IN ('development','internal_test','closed_beta','open_beta','production','legacy_archive')),
  channel_status TEXT NOT NULL DEFAULT 'active'
    CHECK (channel_status IN ('active','paused','retired')),
  channel_policy JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.release_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  release_key TEXT NOT NULL UNIQUE,
  release_name TEXT NOT NULL,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  client_build_registration_id BIGINT REFERENCES rc2.client_build_registrations(id) ON DELETE RESTRICT,
  api_contract_version_id BIGINT REFERENCES rc2.api_contract_versions(id) ON DELETE RESTRICT,
  release_type TEXT NOT NULL
    CHECK (release_type IN ('major','minor','patch','hotfix','content_only','asset_only','rollback','legacy_recovery')),
  release_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (release_status IN ('draft','building','built','validating','approved','published','withdrawn','failed')),
  source_revision TEXT,
  build_identifier TEXT,
  release_notes TEXT,
  manifest_sha256 CHAR(64),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  built_at TIMESTAMPTZ,
  approved_at TIMESTAMPTZ,
  published_at TIMESTAMPTZ,
  CHECK (built_at IS NULL OR built_at >= created_at),
  CHECK (approved_at IS NULL OR built_at IS NOT NULL),
  CHECK (published_at IS NULL OR approved_at IS NOT NULL)
);

CREATE TABLE rc2.release_channel_assignments (
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  channel_id BIGINT NOT NULL REFERENCES rc2.release_channels(id) ON DELETE RESTRICT,
  assignment_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (assignment_status IN ('planned','active','paused','completed','withdrawn')),
  assigned_at TIMESTAMPTZ,
  rollout_priority INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY(release_id, channel_id)
);

CREATE TABLE rc2.release_artifacts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  artifact_key TEXT NOT NULL,
  artifact_type TEXT NOT NULL
    CHECK (artifact_type IN ('client_binary','server_image','database_migration','asset_manifest',
      'asset_package','configuration','symbol_map','documentation','signature','other')),
  artifact_version TEXT,
  storage_reference TEXT NOT NULL,
  media_type TEXT,
  size_bytes BIGINT CHECK (size_bytes IS NULL OR size_bytes >= 0),
  sha256 CHAR(64) NOT NULL,
  signature_reference TEXT,
  rights_status TEXT NOT NULL DEFAULT 'unknown'
    CHECK (rights_status IN ('authorized','owned','licensed','permission_required','restricted','unknown','not_applicable')),
  artifact_status TEXT NOT NULL DEFAULT 'staged'
    CHECK (artifact_status IN ('staged','verified','approved','published','quarantined','withdrawn')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(release_id, artifact_key)
);

CREATE TABLE rc2.release_asset_package_bindings (
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  asset_package_id BIGINT NOT NULL REFERENCES rc2.asset_packages(id) ON DELETE RESTRICT,
  binding_role TEXT NOT NULL DEFAULT 'required'
    CHECK (binding_role IN ('required','optional','on_demand','legacy_compatibility')),
  PRIMARY KEY(release_id, asset_package_id)
);

CREATE TABLE rc2.release_dependency_rules (
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  dependency_key TEXT NOT NULL,
  dependency_type TEXT NOT NULL
    CHECK (dependency_type IN ('application','api_contract','database_schema','asset_package',
      'configuration','platform','runtime','other')),
  minimum_version TEXT,
  maximum_version TEXT,
  required BOOLEAN NOT NULL DEFAULT true,
  dependency_policy JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(release_id, dependency_key, dependency_type)
);

CREATE TABLE rc2.release_validation_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  qa_test_run_id BIGINT REFERENCES rc2.qa_test_runs(id) ON DELETE SET NULL,
  validation_environment TEXT NOT NULL,
  validation_status TEXT NOT NULL
    CHECK (validation_status IN ('passed','failed','warning','blocked','not_run')),
  artifact_integrity_status TEXT NOT NULL DEFAULT 'not_run'
    CHECK (artifact_integrity_status IN ('passed','failed','warning','not_run')),
  compatibility_status TEXT NOT NULL DEFAULT 'not_run'
    CHECK (compatibility_status IN ('passed','failed','warning','not_run')),
  migration_status TEXT NOT NULL DEFAULT 'not_run'
    CHECK (migration_status IN ('passed','failed','warning','not_run')),
  validation_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  executed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  executed_by_reference TEXT
);

CREATE TABLE rc2.release_rollout_plans (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  channel_id BIGINT NOT NULL REFERENCES rc2.release_channels(id) ON DELETE RESTRICT,
  plan_key TEXT NOT NULL UNIQUE,
  rollout_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (rollout_status IN ('draft','approved','scheduled','running','paused','completed','aborted')),
  target_platforms TEXT[] NOT NULL DEFAULT '{}',
  target_regions TEXT[] NOT NULL DEFAULT '{}',
  cohort_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  rollback_release_id BIGINT REFERENCES rc2.release_definitions(id) ON DELETE RESTRICT,
  approved_by_reference TEXT,
  approved_at TIMESTAMPTZ,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at)),
  CHECK (approved_at IS NULL OR approved_by_reference IS NOT NULL)
);

CREATE TABLE rc2.release_rollout_steps (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  rollout_plan_id BIGINT NOT NULL REFERENCES rc2.release_rollout_plans(id) ON DELETE CASCADE,
  step_key TEXT NOT NULL,
  step_order INTEGER NOT NULL CHECK (step_order >= 0),
  target_percentage NUMERIC(5,2) CHECK (target_percentage IS NULL OR target_percentage BETWEEN 0 AND 100),
  target_cohort JSONB NOT NULL DEFAULT '{}'::jsonb,
  step_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (step_status IN ('pending','running','paused','succeeded','failed','rolled_back','skipped')),
  health_gate JSONB NOT NULL DEFAULT '{}'::jsonb,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  outcome_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(rollout_plan_id, step_key),
  UNIQUE(rollout_plan_id, step_order),
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE TABLE rc2.client_update_manifests (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  platform TEXT NOT NULL,
  manifest_version TEXT NOT NULL,
  manifest_format TEXT NOT NULL,
  manifest_sha256 CHAR(64) NOT NULL,
  minimum_installed_build TEXT,
  target_build TEXT NOT NULL,
  update_strategy TEXT NOT NULL
    CHECK (update_strategy IN ('full','delta','hybrid','asset_only','mandatory_reinstall','unknown')),
  manifest_payload JSONB NOT NULL,
  signature_reference TEXT,
  manifest_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (manifest_status IN ('draft','verified','approved','published','withdrawn')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(release_id, platform, manifest_version)
);

CREATE TABLE rc2.client_update_manifest_entries (
  manifest_id BIGINT NOT NULL REFERENCES rc2.client_update_manifests(id) ON DELETE CASCADE,
  artifact_id BIGINT NOT NULL REFERENCES rc2.release_artifacts(id) ON DELETE RESTRICT,
  entry_order INTEGER NOT NULL CHECK (entry_order >= 0),
  operation TEXT NOT NULL
    CHECK (operation IN ('download','replace','add','remove','verify','restart','other')),
  is_required BOOLEAN NOT NULL DEFAULT true,
  entry_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(manifest_id, artifact_id),
  UNIQUE(manifest_id, entry_order)
);

CREATE TABLE rc2.release_installation_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE RESTRICT,
  client_build_registration_id BIGINT REFERENCES rc2.client_build_registrations(id) ON DELETE SET NULL,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  platform TEXT NOT NULL,
  installation_key TEXT,
  event_type TEXT NOT NULL
    CHECK (event_type IN ('update_available','download_started','download_completed','verification_failed',
      'install_started','install_completed','install_failed','launch_verified','rollback_started',
      'rollback_completed','rollback_failed','update_skipped')),
  event_status TEXT NOT NULL DEFAULT 'recorded'
    CHECK (event_status IN ('recorded','accepted','rejected','needs_review')),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  duration_ms BIGINT CHECK (duration_ms IS NULL OR duration_ms >= 0),
  error_code TEXT,
  event_metadata JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_release_install_events_release_time
  ON rc2.release_installation_events(release_id, occurred_at DESC);

CREATE TABLE rc2.release_compatibility_gates (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  gate_key TEXT NOT NULL,
  gate_type TEXT NOT NULL
    CHECK (gate_type IN ('client_build','api_contract','database_schema','asset_package',
      'platform','configuration','minimum_version','maintenance','other')),
  gate_action TEXT NOT NULL
    CHECK (gate_action IN ('allow','warn','block','require_update','read_only')),
  gate_definition JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(release_id, gate_key)
);

CREATE TABLE rc2.release_incident_links (
  release_id BIGINT NOT NULL REFERENCES rc2.release_definitions(id) ON DELETE CASCADE,
  incident_id BIGINT NOT NULL REFERENCES rc2.observability_incidents(id) ON DELETE RESTRICT,
  relation_type TEXT NOT NULL
    CHECK (relation_type IN ('caused','detected_during','mitigated_by','unrelated')),
  PRIMARY KEY(release_id, incident_id, relation_type)
);

-- Release governance:
-- 1. A published release is immutable; corrections create a new release definition.
-- 2. Verify artifact checksum and signature before installation or execution.
-- 3. Execute database migrations through Block 23's trusted migration runner, not client code.
-- 4. Check backup/restore readiness before destructive schema changes.
-- 5. Gate releases by client build, API contract, schema, platform and required asset packages.
-- 6. Roll out by approved cohorts and health gates; pause/abort on defined thresholds.
-- 7. A rollback release does not reverse irreversible data changes; use forward repair or
--    Block 23's documented compensation/recovery plan.
-- 8. Never delete player progress as a routine update operation.
-- 9. Do not distribute protected historical binaries/assets without documented rights.
-- 10. This metadata does not build, sign, host or install software; external CI/CD and delivery
--     services must perform those operations and write verifiable outcomes here.
