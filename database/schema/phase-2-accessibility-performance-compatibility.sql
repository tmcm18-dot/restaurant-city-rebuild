-- Restaurant City Rebuild
-- Phase 2 / Block 16: accessibility, performance and compatibility.
-- Extends versioned UI/navigation, asset delivery and simulation profiles.
-- Modern requirements are reconstruction targets, not claims about the 2009-2012 client.

CREATE TABLE rc2.runtime_platform_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  profile_key TEXT NOT NULL,
  platform_family TEXT NOT NULL
    CHECK (platform_family IN ('web_desktop','web_mobile','desktop_app','tablet','mobile_app','unknown','other')),
  operating_system TEXT,
  browser_engine TEXT,
  runtime_name TEXT,
  runtime_version TEXT,
  input_capabilities TEXT[] NOT NULL DEFAULT '{}',
  viewport_min_width INTEGER CHECK (viewport_min_width IS NULL OR viewport_min_width > 0),
  viewport_min_height INTEGER CHECK (viewport_min_height IS NULL OR viewport_min_height > 0),
  viewport_max_width INTEGER CHECK (viewport_max_width IS NULL OR viewport_max_width > 0),
  viewport_max_height INTEGER CHECK (viewport_max_height IS NULL OR viewport_max_height > 0),
  support_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (support_status IN ('planned','supported','degraded','unsupported','unknown')),
  compatibility_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  CHECK (viewport_max_width IS NULL OR viewport_min_width IS NULL OR viewport_max_width >= viewport_min_width),
  CHECK (viewport_max_height IS NULL OR viewport_min_height IS NULL OR viewport_max_height >= viewport_min_height),
  UNIQUE(game_version_id, profile_key)
);

CREATE TABLE rc2.accessibility_requirements (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  requirement_key TEXT NOT NULL UNIQUE,
  requirement_area TEXT NOT NULL
    CHECK (requirement_area IN ('keyboard','pointer','touch','screen_reader','visual','audio',
      'motion','cognitive','focus','localization','other')),
  description TEXT NOT NULL,
  target_level TEXT NOT NULL DEFAULT 'reconstruction_target'
    CHECK (target_level IN ('historical_observation','reconstruction_target','future_enhancement')),
  test_method TEXT,
  requirement_rules JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.accessibility_profile_requirements (
  navigation_profile_id BIGINT NOT NULL REFERENCES rc2.ui_navigation_profiles(id) ON DELETE CASCADE,
  requirement_id BIGINT NOT NULL REFERENCES rc2.accessibility_requirements(id) ON DELETE RESTRICT,
  implementation_status TEXT NOT NULL DEFAULT 'not_assessed'
    CHECK (implementation_status IN ('not_assessed','not_applicable','planned','implemented','verified','failed')),
  implementation_notes TEXT,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  PRIMARY KEY(navigation_profile_id, requirement_id)
);

CREATE TABLE rc2.performance_budgets (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  platform_profile_id BIGINT REFERENCES rc2.runtime_platform_profiles(id) ON DELETE CASCADE,
  budget_key TEXT NOT NULL,
  metric_key TEXT NOT NULL
    CHECK (metric_key IN ('startup_ms','screen_load_ms','frame_time_ms','frame_rate_fps',
      'memory_bytes','asset_bytes','network_bytes','network_requests','long_task_ms',
      'simulation_tick_ms','audio_voices','other')),
  target_value NUMERIC(20,4),
  warning_value NUMERIC(20,4),
  failure_value NUMERIC(20,4),
  unit TEXT NOT NULL,
  measurement_window TEXT,
  budget_status TEXT NOT NULL DEFAULT 'proposed'
    CHECK (budget_status IN ('proposed','approved','measured','retired')),
  rationale TEXT,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, platform_profile_id, budget_key, metric_key)
);

CREATE TABLE rc2.performance_test_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  platform_profile_id BIGINT REFERENCES rc2.runtime_platform_profiles(id) ON DELETE SET NULL,
  build_identifier TEXT,
  test_suite_key TEXT NOT NULL,
  test_environment JSONB NOT NULL DEFAULT '{}'::jsonb,
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  run_status TEXT NOT NULL DEFAULT 'running'
    CHECK (run_status IN ('running','passed','failed','cancelled','inconclusive')),
  source_commit TEXT,
  notes TEXT,
  CHECK (completed_at IS NULL OR completed_at >= started_at)
);

CREATE TABLE rc2.performance_measurements (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  test_run_id BIGINT NOT NULL REFERENCES rc2.performance_test_runs(id) ON DELETE CASCADE,
  budget_id BIGINT REFERENCES rc2.performance_budgets(id) ON DELETE SET NULL,
  metric_key TEXT NOT NULL,
  measured_value NUMERIC(20,4) NOT NULL,
  unit TEXT NOT NULL,
  sample_count INTEGER CHECK (sample_count IS NULL OR sample_count > 0),
  percentile_key TEXT
    CHECK (percentile_key IS NULL OR percentile_key IN ('min','p50','p75','p90','p95','p99','max','mean')),
  scenario_key TEXT,
  measured_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  measurement_metadata JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.compatibility_test_cases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  test_key TEXT NOT NULL UNIQUE,
  test_area TEXT NOT NULL
    CHECK (test_area IN ('startup','rendering','input','navigation','audio','assets',
      'simulation','network','storage','accessibility','localization','other')),
  description TEXT NOT NULL,
  expected_result TEXT NOT NULL,
  severity TEXT NOT NULL DEFAULT 'major'
    CHECK (severity IN ('blocker','critical','major','minor','informational')),
  automation_level TEXT NOT NULL DEFAULT 'manual'
    CHECK (automation_level IN ('automated','manual','exploratory','not_automatable'))
);

CREATE TABLE rc2.compatibility_test_results (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  test_case_id BIGINT NOT NULL REFERENCES rc2.compatibility_test_cases(id) ON DELETE CASCADE,
  platform_profile_id BIGINT NOT NULL REFERENCES rc2.runtime_platform_profiles(id) ON DELETE CASCADE,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  test_run_key TEXT NOT NULL,
  result_status TEXT NOT NULL
    CHECK (result_status IN ('not_run','passed','failed','blocked','not_applicable','inconclusive')),
  actual_result TEXT,
  defect_reference TEXT,
  tested_at TIMESTAMPTZ,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(test_case_id, platform_profile_id, game_version_id, test_run_key)
);

CREATE TABLE rc2.asset_performance_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  asset_id BIGINT NOT NULL REFERENCES rc2.assets(id) ON DELETE CASCADE,
  platform_profile_id BIGINT NOT NULL REFERENCES rc2.runtime_platform_profiles(id) ON DELETE CASCADE,
  delivery_profile_id BIGINT REFERENCES rc2.asset_delivery_profiles(id) ON DELETE SET NULL,
  loading_strategy TEXT NOT NULL DEFAULT 'unknown'
    CHECK (loading_strategy IN ('eager','on_demand','progressive','cached','streamed','unknown')),
  memory_class TEXT,
  maximum_variant_bytes BIGINT CHECK (maximum_variant_bytes IS NULL OR maximum_variant_bytes >= 0),
  optimization_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(asset_id, platform_profile_id)
);

CREATE TABLE rc2.runtime_quality_issues (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  platform_profile_id BIGINT REFERENCES rc2.runtime_platform_profiles(id) ON DELETE SET NULL,
  issue_key TEXT NOT NULL,
  issue_area TEXT NOT NULL
    CHECK (issue_area IN ('crash','performance','rendering','input','accessibility',
      'audio','asset_loading','network','simulation','compatibility','other')),
  severity TEXT NOT NULL
    CHECK (severity IN ('blocker','critical','major','minor','informational')),
  issue_status TEXT NOT NULL DEFAULT 'open'
    CHECK (issue_status IN ('open','triaged','in_progress','fixed','verified','wont_fix','duplicate')),
  summary TEXT NOT NULL,
  reproduction_steps TEXT,
  first_observed_at TIMESTAMPTZ,
  last_observed_at TIMESTAMPTZ,
  resolved_at TIMESTAMPTZ,
  source_commit TEXT,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, issue_key),
  CHECK (resolved_at IS NULL OR first_observed_at IS NULL OR resolved_at >= first_observed_at)
);

CREATE INDEX idx_performance_measurements_metric
  ON rc2.performance_measurements(metric_key, measured_at DESC);
CREATE INDEX idx_compatibility_results_lookup
  ON rc2.compatibility_test_results(platform_profile_id, game_version_id, result_status);
CREATE INDEX idx_quality_issues_status
  ON rc2.runtime_quality_issues(issue_status, severity, issue_area);

-- Integrity checks requiring application validation:
-- 1. Platform profile, navigation profile, delivery profile and performance budget must agree on version/platform.
-- 2. Measurement units must match the referenced budget metric.
-- 3. A measured budget must have a reproducible test run and environment description.
-- 4. Accessibility verification requires a test result, not merely an implementation flag.
-- 5. Historical observations and modern reconstruction targets must never be conflated.
-- 6. Never invent frame-rate, memory, startup or network targets before baseline measurements.
-- 7. Asset optimization must preserve source files, rights metadata and reproducible transformation records.
-- 8. Compatibility results apply only to the exact tested build/platform/runtime combination.
-- 9. This design has not been executed; validate SQL, migration order and constraints in PostgreSQL.
