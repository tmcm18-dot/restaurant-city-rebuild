-- Restaurant City Rebuild
-- Phase 2 / Block 22: global configuration, parameters and controlled rollout.
-- This is a proposed reconstruction schema, not a claim about original Playfish internals.
-- Depends on rc2.game_versions, rc2.players and the existing admin/security model.

CREATE TABLE rc2.config_namespaces (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  namespace_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  description TEXT,
  namespace_status TEXT NOT NULL DEFAULT 'active'
    CHECK (namespace_status IN ('active','read_only','retired')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.config_parameter_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  namespace_id BIGINT NOT NULL REFERENCES rc2.config_namespaces(id) ON DELETE RESTRICT,
  parameter_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  value_type TEXT NOT NULL
    CHECK (value_type IN ('boolean','integer','decimal','string','json','duration','percentage')),
  default_value JSONB,
  validation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  allowed_scopes TEXT[] NOT NULL DEFAULT ARRAY['global']::TEXT[],
  is_sensitive BOOLEAN NOT NULL DEFAULT false,
  requires_restart BOOLEAN NOT NULL DEFAULT false,
  parameter_status TEXT NOT NULL DEFAULT 'active'
    CHECK (parameter_status IN ('active','deprecated','retired')),
  UNIQUE(namespace_id, parameter_key)
);

CREATE TABLE rc2.config_sets (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  namespace_id BIGINT NOT NULL REFERENCES rc2.config_namespaces(id) ON DELETE RESTRICT,
  config_set_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  config_set_status TEXT NOT NULL DEFAULT 'active'
    CHECK (config_set_status IN ('active','frozen','retired')),
  created_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(namespace_id, config_set_key)
);

CREATE TABLE rc2.config_set_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  config_set_id BIGINT NOT NULL REFERENCES rc2.config_sets(id) ON DELETE RESTRICT,
  version_number INTEGER NOT NULL CHECK (version_number > 0),
  game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  environment_key TEXT NOT NULL DEFAULT 'all',
  platform_key TEXT NOT NULL DEFAULT 'all',
  region_key TEXT NOT NULL DEFAULT 'all',
  version_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (version_status IN ('draft','validated','approved','published','superseded','rejected','rolled_back')),
  change_summary TEXT NOT NULL,
  content_hash CHAR(64),
  created_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  validated_at TIMESTAMPTZ,
  approved_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  approved_at TIMESTAMPTZ,
  published_at TIMESTAMPTZ,
  rollback_of_version_id BIGINT REFERENCES rc2.config_set_versions(id) ON DELETE SET NULL,
  UNIQUE(config_set_id, version_number),
  CHECK (validated_at IS NULL OR validated_at >= created_at),
  CHECK (approved_at IS NULL OR (validated_at IS NOT NULL AND approved_at >= validated_at)),
  CHECK (published_at IS NULL OR (approved_at IS NOT NULL AND published_at >= approved_at))
);

CREATE TABLE rc2.config_values (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  config_set_version_id BIGINT NOT NULL REFERENCES rc2.config_set_versions(id) ON DELETE CASCADE,
  parameter_definition_id BIGINT NOT NULL REFERENCES rc2.config_parameter_definitions(id) ON DELETE RESTRICT,
  value_json JSONB NOT NULL,
  value_source TEXT NOT NULL DEFAULT 'explicit'
    CHECK (value_source IN ('explicit','default','derived','migration')),
  notes TEXT,
  UNIQUE(config_set_version_id, parameter_definition_id)
);

CREATE TABLE rc2.config_validation_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  config_set_version_id BIGINT NOT NULL REFERENCES rc2.config_set_versions(id) ON DELETE CASCADE,
  validation_status TEXT NOT NULL
    CHECK (validation_status IN ('passed','failed','warning','cancelled')),
  validator_version TEXT NOT NULL,
  validation_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  executed_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  CHECK (completed_at IS NULL OR completed_at >= started_at)
);

CREATE TABLE rc2.config_publications (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  config_set_version_id BIGINT NOT NULL REFERENCES rc2.config_set_versions(id) ON DELETE RESTRICT,
  publication_status TEXT NOT NULL DEFAULT 'scheduled'
    CHECK (publication_status IN ('scheduled','staged','active','paused','completed','cancelled','rolled_back','failed')),
  rollout_strategy TEXT NOT NULL DEFAULT 'all_at_once'
    CHECK (rollout_strategy IN ('all_at_once','percentage','allowlist','cohort','manual')),
  rollout_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  requested_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  approved_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  published_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  scheduled_at TIMESTAMPTZ,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (approved_by_player_id IS NULL OR approved_by_player_id <> requested_by_player_id),
  CHECK (started_at IS NULL OR scheduled_at IS NULL OR started_at >= scheduled_at),
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE TABLE rc2.config_rollout_steps (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  publication_id BIGINT NOT NULL REFERENCES rc2.config_publications(id) ON DELETE CASCADE,
  step_order INTEGER NOT NULL CHECK (step_order >= 0),
  cohort_key TEXT NOT NULL,
  rollout_percentage NUMERIC(5,2) NOT NULL CHECK (rollout_percentage BETWEEN 0 AND 100),
  step_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (step_status IN ('pending','active','completed','paused','failed','skipped')),
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  step_metrics JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(publication_id, step_order),
  UNIQUE(publication_id, cohort_key),
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE TABLE rc2.config_feature_flags (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  flag_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  description TEXT,
  default_enabled BOOLEAN NOT NULL DEFAULT false,
  flag_status TEXT NOT NULL DEFAULT 'active'
    CHECK (flag_status IN ('active','deprecated','retired')),
  owner_namespace_id BIGINT REFERENCES rc2.config_namespaces(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.config_feature_flag_rules (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  feature_flag_id BIGINT NOT NULL REFERENCES rc2.config_feature_flags(id) ON DELETE CASCADE,
  config_set_version_id BIGINT REFERENCES rc2.config_set_versions(id) ON DELETE CASCADE,
  environment_key TEXT NOT NULL DEFAULT 'all',
  game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  rule_priority INTEGER NOT NULL DEFAULT 0,
  enabled BOOLEAN NOT NULL,
  targeting_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  rule_status TEXT NOT NULL DEFAULT 'active'
    CHECK (rule_status IN ('draft','active','paused','expired','retired')),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at)
);

CREATE INDEX idx_config_versions_target
  ON rc2.config_set_versions(environment_key, platform_key, region_key, game_version_id, version_status);
CREATE INDEX idx_config_publications_status
  ON rc2.config_publications(publication_status, scheduled_at);
CREATE INDEX idx_config_flag_rules_lookup
  ON rc2.config_feature_flag_rules(feature_flag_id, environment_key, rule_priority DESC);

-- Configuration governance requirements:
-- 1. Published config versions are immutable; edits create a new version.
-- 2. Resolve values deterministically: exact environment/platform/region/build scope,
--    then documented fallback scopes, then parameter default. Never merge ambiguously.
-- 3. Validate value_type, validation_rules, allowed_scopes and cross-parameter invariants
--    before approval. JSONB storage does not replace typed validation.
-- 4. Critical economy, reward, progression and simulation parameters require independent approval.
-- 5. Feature flags are rollout controls, not substitutes for authorization or security policy.
-- 6. Rollout percentages/cohorts must be deterministic and server-evaluated.
-- 7. A rollback publishes a prior known-good configuration as a new controlled publication;
--    it does not rewrite or delete historical versions.
-- 8. Clients may receive only the configuration subset intended for their build/platform.
--    Secrets and privileged operational values must never be sent to clients.
-- 9. Record publication and rollback actions in rc2.admin_action_records and security audit.
-- 10. This schema has not been executed; validate DDL, migration order and resolution logic in PostgreSQL.
