-- Restaurant City Rebuild
-- Phase 2 / Block 29: customer lifecycle, service cycle, service quality and restaurant popularity.
-- Extension schema only. Historical formulas, thresholds and effects require versioned evidence.
-- Reuses customer visits/orders, satisfaction events, service jobs, simulation and analytics.

CREATE TABLE rc2.customer_service_outcomes (
  customer_visit_id BIGINT PRIMARY KEY REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  restaurant_session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  outcome_status TEXT NOT NULL
    CHECK (outcome_status IN ('served','partially_served','departed_unserved','cancelled','interrupted','unknown')),
  arrived_at TIMESTAMPTZ NOT NULL,
  first_service_at TIMESTAMPTZ,
  last_service_at TIMESTAMPTZ,
  departed_at TIMESTAMPTZ,
  wait_duration_ms BIGINT CHECK (wait_duration_ms IS NULL OR wait_duration_ms >= 0),
  service_duration_ms BIGINT CHECK (service_duration_ms IS NULL OR service_duration_ms >= 0),
  total_duration_ms BIGINT CHECK (total_duration_ms IS NULL OR total_duration_ms >= 0),
  orders_total INTEGER NOT NULL DEFAULT 0 CHECK (orders_total >= 0),
  orders_served INTEGER NOT NULL DEFAULT 0 CHECK (orders_served >= 0),
  orders_cancelled INTEGER NOT NULL DEFAULT 0 CHECK (orders_cancelled >= 0),
  complaints_total INTEGER NOT NULL DEFAULT 0 CHECK (complaints_total >= 0),
  final_satisfaction SMALLINT CHECK (final_satisfaction BETWEEN 0 AND 100),
  spend_amount NUMERIC(14,2) CHECK (spend_amount IS NULL OR spend_amount >= 0),
  currency_code TEXT,
  outcome_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  calculated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  source_revision TEXT NOT NULL,
  CHECK (orders_served <= orders_total),
  CHECK (orders_cancelled <= orders_total),
  CHECK (first_service_at IS NULL OR first_service_at >= arrived_at),
  CHECK (last_service_at IS NULL OR first_service_at IS NULL OR last_service_at >= first_service_at),
  CHECK (departed_at IS NULL OR departed_at >= arrived_at)
);

CREATE INDEX idx_customer_service_outcomes_restaurant_time
  ON rc2.customer_service_outcomes(restaurant_id, arrived_at DESC);

CREATE TABLE rc2.customer_service_metric_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  metric_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  metric_family TEXT NOT NULL
    CHECK (metric_family IN ('speed','completion','satisfaction','reliability','spending','other')),
  unit_key TEXT NOT NULL,
  aggregation_key TEXT NOT NULL
    CHECK (aggregation_key IN ('count','sum','average','median','percentile','rate','ratio','custom')),
  calculation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  target_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, metric_key)
);

CREATE TABLE rc2.customer_service_metric_observations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  metric_definition_id BIGINT NOT NULL REFERENCES rc2.customer_service_metric_definitions(id) ON DELETE RESTRICT,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  period_start TIMESTAMPTZ NOT NULL,
  period_end TIMESTAMPTZ NOT NULL,
  metric_value NUMERIC(20,6),
  sample_count BIGINT NOT NULL DEFAULT 0 CHECK (sample_count >= 0),
  excluded_count BIGINT NOT NULL DEFAULT 0 CHECK (excluded_count >= 0),
  observation_status TEXT NOT NULL DEFAULT 'calculated'
    CHECK (observation_status IN ('calculated','provisional','incomplete','invalidated')),
  calculation_method TEXT NOT NULL,
  source_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  calculated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(metric_definition_id, restaurant_id, period_start, period_end),
  CHECK (period_end > period_start)
);

CREATE INDEX idx_customer_service_metrics_period
  ON rc2.customer_service_metric_observations(restaurant_id, period_end DESC);

CREATE TABLE rc2.restaurant_popularity_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  popularity_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  score_unit TEXT NOT NULL DEFAULT 'index',
  calculation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  eligible_inputs JSONB NOT NULL DEFAULT '[]'::jsonb,
  ranking_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, popularity_key)
);

CREATE TABLE rc2.restaurant_popularity_observations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  popularity_definition_id BIGINT NOT NULL REFERENCES rc2.restaurant_popularity_definitions(id) ON DELETE RESTRICT,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  period_start TIMESTAMPTZ NOT NULL,
  period_end TIMESTAMPTZ NOT NULL,
  popularity_value NUMERIC(20,6),
  rank_position INTEGER CHECK (rank_position IS NULL OR rank_position >= 1),
  sample_count BIGINT NOT NULL DEFAULT 0 CHECK (sample_count >= 0),
  observation_status TEXT NOT NULL DEFAULT 'calculated'
    CHECK (observation_status IN ('calculated','provisional','incomplete','invalidated')),
  calculation_method TEXT NOT NULL,
  source_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  calculated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(popularity_definition_id, restaurant_id, period_start, period_end),
  CHECK (period_end > period_start)
);

CREATE INDEX idx_restaurant_popularity_rank
  ON rc2.restaurant_popularity_observations(popularity_definition_id, period_end DESC, rank_position);

CREATE TABLE rc2.restaurant_popularity_components (
  observation_id BIGINT NOT NULL REFERENCES rc2.restaurant_popularity_observations(id) ON DELETE CASCADE,
  component_key TEXT NOT NULL,
  component_value NUMERIC(20,6),
  component_weight NUMERIC(12,6),
  contribution_value NUMERIC(20,6),
  sample_count BIGINT NOT NULL DEFAULT 0 CHECK (sample_count >= 0),
  component_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(observation_id, component_key)
);

CREATE TABLE rc2.customer_demand_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  profile_key TEXT NOT NULL,
  spawn_profile_id BIGINT REFERENCES rc2.customer_spawn_profiles(id) ON DELETE RESTRICT,
  popularity_definition_id BIGINT REFERENCES rc2.restaurant_popularity_definitions(id) ON DELETE RESTRICT,
  demand_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  effective_from TIMESTAMPTZ,
  effective_until TIMESTAMPTZ,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, profile_key),
  CHECK (effective_until IS NULL OR effective_from IS NULL OR effective_until > effective_from)
);

-- Integrity and interpretation requirements:
-- 1. customer_visits, customer_orders, customer_satisfaction_events and service_jobs remain
--    canonical operational records. This block adds outcome projections and analytical definitions.
-- 2. customer_service_outcomes must be derived from those records in a reproducible process;
--    preserve source_revision and source_snapshot so recalculation is auditable.
-- 3. Do not add elapsed durations from overlapping intervals. Define wait/service boundaries
--    in the versioned calculation_rules and document treatment of missing timestamps.
-- 4. Currency amounts are comparable only within the same currency and compatible game version.
-- 5. Popularity is not assumed to be a historical game mechanic. A definition is usable only
--    when its formula and inputs are supported for that exact game version.
-- 6. Do not treat social leaderboard rank, visit count, satisfaction or revenue as interchangeable.
-- 7. Popularity observations are analytical snapshots; they never directly mutate spawn rates,
--    customer state, wallet balances, progression or live configuration.
-- 8. A demand profile may influence simulation only through an approved, version-compatible
--    runtime rule; no popularity-to-spawn effect is presumed by this schema.
-- 9. Keep player identity and personal data out of customer outcome snapshots unless necessary
--    and explicitly authorized. Use aggregates/pseudonymous keys where appropriate.
-- 10. Historical values, formulas, thresholds, weighting, sample windows and rank rules must
--     be recovered and cited; do not seed invented values.
-- 11. This is a design artifact; validate dependencies, migrations, constraints and calculations
--     in PostgreSQL before implementation.
