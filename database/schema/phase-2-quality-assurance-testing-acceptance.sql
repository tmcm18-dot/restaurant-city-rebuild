-- Restaurant City Rebuild
-- Phase 2 / Block 20: quality assurance, integration testing and acceptance.
-- Test-management schema. It records plans/results; it does not execute tests.
-- References existing version/evidence/observability structures.

CREATE TABLE rc2.qa_test_suites (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  suite_key TEXT NOT NULL UNIQUE,
  suite_name TEXT NOT NULL,
  suite_type TEXT NOT NULL
    CHECK (suite_type IN ('unit','integration','system','end_to_end','regression',
      'security','performance','recovery','accessibility','compatibility','acceptance')),
  scope_description TEXT NOT NULL,
  suite_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (suite_status IN ('draft','active','deprecated','retired')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.qa_test_cases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  suite_id BIGINT NOT NULL REFERENCES rc2.qa_test_suites(id) ON DELETE RESTRICT,
  test_key TEXT NOT NULL UNIQUE,
  test_name TEXT NOT NULL,
  test_level TEXT NOT NULL
    CHECK (test_level IN ('unit','integration','system','end_to_end','acceptance')),
  test_area TEXT NOT NULL
    CHECK (test_area IN ('content','accounts','restaurant_state','placement','navigation',
      'employees','customers','recipes','inventory','economy','progression','social','events',
      'simulation','api','synchronization','security','backup_restore','observability',
      'performance','accessibility','localization','compatibility','other')),
  priority TEXT NOT NULL DEFAULT 'normal'
    CHECK (priority IN ('critical','high','normal','low')),
  test_description TEXT NOT NULL,
  preconditions JSONB NOT NULL DEFAULT '{}'::jsonb,
  input_fixture_reference TEXT,
  steps JSONB NOT NULL DEFAULT '[]'::jsonb,
  expected_result JSONB NOT NULL DEFAULT '{}'::jsonb,
  automation_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (automation_status IN ('planned','automated','manual','blocked','not_automatable')),
  case_status TEXT NOT NULL DEFAULT 'active'
    CHECK (case_status IN ('draft','active','deprecated','retired')),
  UNIQUE(suite_id, test_key)
);

CREATE TABLE rc2.qa_test_case_dependencies (
  test_case_id BIGINT NOT NULL REFERENCES rc2.qa_test_cases(id) ON DELETE CASCADE,
  depends_on_test_case_id BIGINT NOT NULL REFERENCES rc2.qa_test_cases(id) ON DELETE RESTRICT,
  dependency_reason TEXT,
  PRIMARY KEY(test_case_id, depends_on_test_case_id),
  CHECK (test_case_id <> depends_on_test_case_id)
);

CREATE TABLE rc2.qa_test_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  suite_id BIGINT NOT NULL REFERENCES rc2.qa_test_suites(id) ON DELETE RESTRICT,
  game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
  build_identifier TEXT,
  source_commit TEXT,
  environment_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  runner_type TEXT NOT NULL DEFAULT 'manual'
    CHECK (runner_type IN ('manual','automated','mixed')),
  run_status TEXT NOT NULL DEFAULT 'planned'
    CHECK (run_status IN ('planned','running','passed','failed','blocked','cancelled','inconclusive')),
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  executed_by TEXT,
  summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE INDEX idx_qa_test_runs_suite_time
  ON rc2.qa_test_runs(suite_id, started_at DESC);

CREATE TABLE rc2.qa_test_results (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  test_run_id BIGINT NOT NULL REFERENCES rc2.qa_test_runs(id) ON DELETE CASCADE,
  test_case_id BIGINT NOT NULL REFERENCES rc2.qa_test_cases(id) ON DELETE RESTRICT,
  result_status TEXT NOT NULL
    CHECK (result_status IN ('passed','failed','blocked','skipped','inconclusive','not_run')),
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  actual_result JSONB NOT NULL DEFAULT '{}'::jsonb,
  failure_message TEXT,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  observability_incident_id BIGINT REFERENCES rc2.observability_incidents(id) ON DELETE SET NULL,
  defect_key TEXT,
  attempt_number INTEGER NOT NULL DEFAULT 1 CHECK (attempt_number >= 1),
  UNIQUE(test_run_id, test_case_id, attempt_number),
  CHECK (completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at)),
  CHECK (result_status <> 'failed' OR failure_message IS NOT NULL OR defect_key IS NOT NULL)
);

CREATE INDEX idx_qa_test_results_case_status
  ON rc2.qa_test_results(test_case_id, result_status);
CREATE INDEX idx_qa_test_results_run_status
  ON rc2.qa_test_results(test_run_id, result_status);

CREATE TABLE rc2.qa_defects (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  defect_key TEXT NOT NULL UNIQUE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  defect_area TEXT NOT NULL,
  severity TEXT NOT NULL
    CHECK (severity IN ('blocker','critical','major','minor','trivial')),
  defect_status TEXT NOT NULL DEFAULT 'open'
    CHECK (defect_status IN ('open','triaged','in_progress','fixed','ready_for_retest',
      'verified','reopened','wont_fix','duplicate')),
  first_detected_run_id BIGINT REFERENCES rc2.qa_test_runs(id) ON DELETE SET NULL,
  affected_game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
  source_commit TEXT,
  reproduction_steps JSONB NOT NULL DEFAULT '[]'::jsonb,
  expected_behavior TEXT,
  actual_behavior TEXT,
  resolution_commit TEXT,
  detected_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at TIMESTAMPTZ,
  verified_at TIMESTAMPTZ,
  CHECK (resolved_at IS NULL OR resolved_at >= detected_at),
  CHECK (verified_at IS NULL OR (resolved_at IS NOT NULL AND verified_at >= resolved_at))
);

CREATE INDEX idx_qa_defects_status_severity
  ON rc2.qa_defects(defect_status, severity, detected_at DESC);

CREATE TABLE rc2.qa_test_result_defects (
  test_result_id BIGINT NOT NULL REFERENCES rc2.qa_test_results(id) ON DELETE CASCADE,
  defect_id BIGINT NOT NULL REFERENCES rc2.qa_defects(id) ON DELETE RESTRICT,
  relation_type TEXT NOT NULL DEFAULT 'found'
    CHECK (relation_type IN ('found','reproduces','regression','blocked_by')),
  PRIMARY KEY(test_result_id, defect_id, relation_type)
);

CREATE TABLE rc2.qa_acceptance_criteria (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  criterion_key TEXT NOT NULL UNIQUE,
  criterion_name TEXT NOT NULL,
  criterion_area TEXT NOT NULL,
  requirement TEXT NOT NULL,
  verification_method TEXT NOT NULL,
  severity_if_failed TEXT NOT NULL DEFAULT 'major'
    CHECK (severity_if_failed IN ('blocker','critical','major','minor')),
  criterion_status TEXT NOT NULL DEFAULT 'proposed'
    CHECK (criterion_status IN ('proposed','approved','retired'))
);

CREATE TABLE rc2.qa_acceptance_evaluations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  criterion_id BIGINT NOT NULL REFERENCES rc2.qa_acceptance_criteria(id) ON DELETE RESTRICT,
  test_run_id BIGINT NOT NULL REFERENCES rc2.qa_test_runs(id) ON DELETE CASCADE,
  evaluation_status TEXT NOT NULL
    CHECK (evaluation_status IN ('met','not_met','not_evaluated','waived','inconclusive')),
  evaluation_notes TEXT,
  evaluated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  evaluated_by TEXT,
  waiver_reason TEXT,
  CHECK (evaluation_status <> 'waived' OR waiver_reason IS NOT NULL),
  UNIQUE(criterion_id, test_run_id)
);

CREATE TABLE rc2.qa_module_coverage (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  test_case_id BIGINT NOT NULL REFERENCES rc2.qa_test_cases(id) ON DELETE CASCADE,
  module_key TEXT NOT NULL,
  coverage_kind TEXT NOT NULL
    CHECK (coverage_kind IN ('behavior','schema','api_contract','migration','security_control',
      'historical_version','user_journey','failure_mode')),
  coverage_notes TEXT,
  UNIQUE(test_case_id, module_key, coverage_kind)
);

CREATE INDEX idx_qa_module_coverage_module
  ON rc2.qa_module_coverage(module_key, coverage_kind);

-- Acceptance and execution invariants:
-- 1. A test case is a specification until a test run records an actual result.
-- 2. A run is not passed if any required case failed, is blocked or remains unexecuted.
-- 3. Retests create new attempts/results; do not overwrite the original failure history.
-- 4. A defect is fixed only after a change is recorded and the relevant regression test passes.
-- 5. Critical economy, inventory, ownership and security invariants require server-side tests.
-- 6. Test fixtures must be synthetic or explicitly authorized; never use live player secrets.
-- 7. Every result must identify the tested build, commit and environment through its run.
-- 8. Historical-version acceptance applies only to the exact build/runtime tested.
-- 9. Waivers require a documented reason and authorized review outside this schema.
-- 10. This schema manages test evidence; it does not execute test code or certify modules.
-- 11. Validate migration order, constraints and test workflows in PostgreSQL before implementation.
