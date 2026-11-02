-- Restaurant City Rebuild
-- Phase 2 / Block 8: employees, customers, behavior and service performance.
-- Extensions only: core employees, customer_visits, customer_orders, service_jobs,
-- actor states, progression and financial events are defined in earlier blocks.
-- Historical parameters must be versioned and evidence-backed.

CREATE TABLE rc2.employee_role_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  role_id BIGINT NOT NULL REFERENCES rc2.employee_roles_v2(id) ON DELETE CASCADE,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  role_key TEXT NOT NULL,
  role_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, role_key),
  UNIQUE(role_id, game_version_id)
);

CREATE TABLE rc2.employee_skill_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  skill_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  applicable_roles JSONB NOT NULL DEFAULT '[]'::jsonb,
  skill_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, skill_key)
);

CREATE TABLE rc2.employee_skill_progress (
  employee_id BIGINT NOT NULL REFERENCES rc2.employees(id) ON DELETE CASCADE,
  skill_definition_id BIGINT NOT NULL REFERENCES rc2.employee_skill_definitions(id),
  skill_level SMALLINT NOT NULL DEFAULT 0 CHECK (skill_level >= 0),
  experience_points BIGINT NOT NULL DEFAULT 0 CHECK (experience_points >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  skill_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(employee_id, skill_definition_id)
);

CREATE TABLE rc2.employee_employment_records (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employee_id BIGINT NOT NULL REFERENCES rc2.employees(id) ON DELETE CASCADE,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  employment_status TEXT NOT NULL DEFAULT 'active'
    CHECK (employment_status IN ('offered','active','suspended','dismissed','resigned','expired')),
  hired_at TIMESTAMPTZ,
  ended_at TIMESTAMPTZ,
  hiring_source TEXT,
  hiring_cost NUMERIC(14,2) CHECK (hiring_cost IS NULL OR hiring_cost >= 0),
  compensation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  employment_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (ended_at IS NULL OR (hired_at IS NOT NULL AND ended_at >= hired_at))
);

CREATE INDEX idx_employee_employment_active
  ON rc2.employee_employment_records(restaurant_id, employment_status);

CREATE TABLE rc2.employee_schedule_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employee_id BIGINT NOT NULL REFERENCES rc2.employees(id) ON DELETE CASCADE,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  schedule_key TEXT NOT NULL,
  timezone_name TEXT,
  schedule_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  valid_from TIMESTAMPTZ,
  valid_until TIMESTAMPTZ,
  is_enabled BOOLEAN NOT NULL DEFAULT true,
  CHECK (valid_until IS NULL OR valid_from IS NULL OR valid_until > valid_from)
);

CREATE TABLE rc2.employee_work_sessions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employee_id BIGINT NOT NULL REFERENCES rc2.employees(id) ON DELETE CASCADE,
  restaurant_session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  work_status TEXT NOT NULL DEFAULT 'working'
    CHECK (work_status IN ('scheduled','working','break','completed','absent','cancelled')),
  started_at TIMESTAMPTZ,
  ended_at TIMESTAMPTZ,
  performance_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (ended_at IS NULL OR (started_at IS NOT NULL AND ended_at >= started_at))
);

CREATE TABLE rc2.employee_performance_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  employee_id BIGINT NOT NULL REFERENCES rc2.employees(id) ON DELETE CASCADE,
  restaurant_session_id BIGINT REFERENCES rc2.restaurant_sessions(id) ON DELETE SET NULL,
  service_job_id BIGINT REFERENCES rc2.service_jobs(id) ON DELETE SET NULL,
  event_type TEXT NOT NULL
    CHECK (event_type IN ('job_started','job_completed','job_failed','customer_served','mistake','skill_xp','other')),
  performance_delta NUMERIC(12,3),
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE
);

CREATE INDEX idx_employee_performance_time
  ON rc2.employee_performance_events(employee_id, occurred_at DESC);

CREATE TABLE rc2.customer_archetypes (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  archetype_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  behavior_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  preference_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  patience_profile JSONB NOT NULL DEFAULT '{}'::jsonb,
  spending_profile JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, archetype_key)
);

CREATE TABLE rc2.customer_spawn_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  profile_key TEXT NOT NULL,
  spawn_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  archetype_weights JSONB NOT NULL DEFAULT '{}'::jsonb,
  capacity_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, profile_key)
);

CREATE TABLE rc2.customer_visit_behavior (
  customer_visit_id BIGINT PRIMARY KEY REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  archetype_id BIGINT REFERENCES rc2.customer_archetypes(id),
  patience_initial NUMERIC(8,3) CHECK (patience_initial IS NULL OR patience_initial >= 0),
  patience_remaining NUMERIC(8,3) CHECK (patience_remaining IS NULL OR patience_remaining >= 0),
  satisfaction_initial SMALLINT CHECK (satisfaction_initial BETWEEN 0 AND 100),
  satisfaction_final SMALLINT CHECK (satisfaction_final BETWEEN 0 AND 100),
  behavior_state TEXT,
  preference_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  behavior_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  departed_reason TEXT
);

CREATE TABLE rc2.customer_satisfaction_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_visit_id BIGINT NOT NULL REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  event_type TEXT NOT NULL
    CHECK (event_type IN ('arrival','seated','order_placed','service_delay','order_served','mistake','complaint','departure','other')),
  satisfaction_delta SMALLINT,
  patience_delta NUMERIC(8,3),
  reason_key TEXT,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE
);

CREATE INDEX idx_customer_satisfaction_visit_time
  ON rc2.customer_satisfaction_events(customer_visit_id, occurred_at);

CREATE TABLE rc2.customer_tips (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_visit_id BIGINT NOT NULL REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  employee_id BIGINT REFERENCES rc2.employees(id) ON DELETE SET NULL,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  currency_code TEXT NOT NULL,
  amount NUMERIC(14,2) NOT NULL CHECK (amount >= 0),
  tip_reason TEXT,
  wallet_transaction_id BIGINT REFERENCES rc2.wallet_transactions(id),
  financial_event_id BIGINT REFERENCES rc2.restaurant_financial_events(id),
  granted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE
);

-- Service-side invariants:
-- 1. Employee role, skills and behavior rules must be compatible with the active game version.
-- 2. Hiring/dismissal and any fee or salary ledger entries must be transactional and idempotent.
-- 3. Do not assume employees earn levels or skills unless evidence supports that build.
-- 4. Customer archetypes are templates; each visit stores a snapshot so later balance changes
--    do not rewrite historical simulation results.
-- 5. Patience, satisfaction, tips and spawn rates are server-authoritative simulation outputs.
-- 6. Tip grants must reconcile with wallet_transactions and restaurant_financial_events exactly once.
-- 7. Existing actor_state_history and service_job_events remain the canonical transition/job logs.
-- 8. Avoid duplicating customer orders, visits, service jobs or employee identities in this extension.
