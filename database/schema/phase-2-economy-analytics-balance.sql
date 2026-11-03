-- Restaurant City Rebuild | Phase 2 / Block 27
-- Economic analytics and game balance. Analytical projections only; no wallet ledger replacement.

CREATE TABLE rc2.economy_metric_definitions (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 metric_key TEXT NOT NULL,
 metric_version INTEGER NOT NULL DEFAULT 1 CHECK(metric_version > 0),
 metric_name TEXT NOT NULL,
 metric_family TEXT NOT NULL CHECK(metric_family IN
  ('currency_supply','currency_flow','sink_source','pricing','affordability','progression',
   'inventory_cost','reward_efficiency','profitability','balance','other')),
 description TEXT,
 unit TEXT NOT NULL,
 calculation_method TEXT NOT NULL,
 required_inputs JSONB NOT NULL DEFAULT '{}'::jsonb,
 metric_status TEXT NOT NULL DEFAULT 'draft' CHECK(metric_status IN ('draft','active','deprecated','retired')),
 UNIQUE(metric_key,metric_version),
 CHECK(jsonb_typeof(required_inputs)='object')
);

CREATE TABLE rc2.economy_analysis_runs (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 run_key TEXT NOT NULL,
 run_version INTEGER NOT NULL DEFAULT 1 CHECK(run_version > 0),
 game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
 analysis_type TEXT NOT NULL CHECK(analysis_type IN
  ('historical','baseline','simulation','scenario_comparison','regression','balance_review')),
 period_start TIMESTAMPTZ,
 period_end TIMESTAMPTZ,
 currency_code TEXT,
 run_status TEXT NOT NULL DEFAULT 'planned'
  CHECK(run_status IN ('planned','running','completed','failed','inconclusive')),
 source_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
 methodology JSONB NOT NULL DEFAULT '{}'::jsonb,
 started_at TIMESTAMPTZ,
 completed_at TIMESTAMPTZ,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 UNIQUE(run_key,run_version),
 CHECK(period_end IS NULL OR period_start IS NULL OR period_end > period_start),
 CHECK(completed_at IS NULL OR (started_at IS NOT NULL AND completed_at >= started_at))
);

CREATE TABLE rc2.economy_metric_observations (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 analysis_run_id BIGINT NOT NULL REFERENCES rc2.economy_analysis_runs(id) ON DELETE CASCADE,
 metric_definition_id BIGINT NOT NULL REFERENCES rc2.economy_metric_definitions(id) ON DELETE RESTRICT,
 period_start TIMESTAMPTZ,
 period_end TIMESTAMPTZ,
 currency_code TEXT,
 segment_key TEXT NOT NULL DEFAULT 'all',
 metric_value NUMERIC(28,8) NOT NULL,
 sample_size BIGINT CHECK(sample_size IS NULL OR sample_size >= 0),
 denominator_value NUMERIC(28,8),
 confidence_low NUMERIC(28,8),
 confidence_high NUMERIC(28,8),
 calculation_notes JSONB NOT NULL DEFAULT '{}'::jsonb,
 CHECK(period_end IS NULL OR period_start IS NULL OR period_end > period_start),
 CHECK(denominator_value IS NULL OR denominator_value >= 0),
 CHECK(confidence_high IS NULL OR confidence_low IS NULL OR confidence_high >= confidence_low)
);

CREATE INDEX idx_economy_metric_observations_run
 ON rc2.economy_metric_observations(analysis_run_id,metric_definition_id);

CREATE TABLE rc2.economy_flow_summaries (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 analysis_run_id BIGINT NOT NULL REFERENCES rc2.economy_analysis_runs(id) ON DELETE CASCADE,
 currency_code TEXT NOT NULL,
 flow_period_start TIMESTAMPTZ NOT NULL,
 flow_period_end TIMESTAMPTZ NOT NULL,
 flow_category TEXT NOT NULL,
 flow_direction TEXT NOT NULL CHECK(flow_direction IN ('source','sink','transfer','reversal','unclassified')),
 gross_amount NUMERIC(28,8) NOT NULL CHECK(gross_amount >= 0),
 transaction_count BIGINT NOT NULL CHECK(transaction_count >= 0),
 distinct_wallet_count BIGINT CHECK(distinct_wallet_count IS NULL OR distinct_wallet_count >= 0),
 source_table_key TEXT NOT NULL,
 source_filter JSONB NOT NULL DEFAULT '{}'::jsonb,
 CHECK(flow_period_end > flow_period_start)
);

CREATE TABLE rc2.economy_price_observations (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 analysis_run_id BIGINT NOT NULL REFERENCES rc2.economy_analysis_runs(id) ON DELETE CASCADE,
 game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
 offer_id BIGINT REFERENCES rc2.shop_offers(id) ON DELETE SET NULL,
 price_key TEXT NOT NULL,
 currency_code TEXT NOT NULL,
 observed_price NUMERIC(18,4) NOT NULL CHECK(observed_price >= 0),
 quantity NUMERIC(14,3) NOT NULL DEFAULT 1 CHECK(quantity > 0),
 normalized_unit_price NUMERIC(18,8) NOT NULL CHECK(normalized_unit_price >= 0),
 required_level INTEGER CHECK(required_level IS NULL OR required_level >= 1),
 observed_at TIMESTAMPTZ NOT NULL,
 verification_status TEXT NOT NULL DEFAULT 'provisional'
  CHECK(verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
 evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
 price_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_economy_price_observations_key_time
 ON rc2.economy_price_observations(price_key,observed_at DESC);

CREATE TABLE rc2.economy_balance_scenarios (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 scenario_key TEXT NOT NULL,
 scenario_version INTEGER NOT NULL DEFAULT 1 CHECK(scenario_version > 0),
 scenario_name TEXT NOT NULL,
 description TEXT,
 base_game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
 currency_code TEXT,
 scenario_status TEXT NOT NULL DEFAULT 'draft'
  CHECK(scenario_status IN ('draft','approved','running','completed','rejected','retired')),
 assumptions JSONB NOT NULL DEFAULT '{}'::jsonb,
 created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 UNIQUE(scenario_key,scenario_version)
);

CREATE TABLE rc2.economy_scenario_parameters (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 scenario_id BIGINT NOT NULL REFERENCES rc2.economy_balance_scenarios(id) ON DELETE CASCADE,
 parameter_key TEXT NOT NULL,
 baseline_value JSONB NOT NULL,
 scenario_value JSONB NOT NULL,
 unit TEXT,
 rationale TEXT,
 evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
 UNIQUE(scenario_id,parameter_key)
);

CREATE TABLE rc2.economy_scenario_results (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 scenario_id BIGINT NOT NULL REFERENCES rc2.economy_balance_scenarios(id) ON DELETE CASCADE,
 analysis_run_id BIGINT REFERENCES rc2.economy_analysis_runs(id) ON DELETE SET NULL,
 result_key TEXT NOT NULL,
 result_value NUMERIC(28,8),
 result_unit TEXT,
 result_status TEXT NOT NULL DEFAULT 'measured'
  CHECK(result_status IN ('measured','estimated','projected','inconclusive')),
 comparison_baseline NUMERIC(28,8),
 delta_value NUMERIC(28,8),
 result_details JSONB NOT NULL DEFAULT '{}'::jsonb,
 UNIQUE(scenario_id,analysis_run_id,result_key)
);

CREATE TABLE rc2.economy_balance_alerts (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 analysis_run_id BIGINT REFERENCES rc2.economy_analysis_runs(id) ON DELETE SET NULL,
 alert_key TEXT NOT NULL,
 severity TEXT NOT NULL CHECK(severity IN ('info','warning','high','critical')),
 affected_metric_key TEXT,
 currency_code TEXT,
 observed_value NUMERIC(28,8),
 expected_minimum NUMERIC(28,8),
 expected_maximum NUMERIC(28,8),
 alert_status TEXT NOT NULL DEFAULT 'open'
  CHECK(alert_status IN ('open','investigating','accepted_risk','resolved','false_positive')),
 detected_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 explanation TEXT,
 supporting_data JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.economy_balance_reviews (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 scenario_id BIGINT REFERENCES rc2.economy_balance_scenarios(id) ON DELETE SET NULL,
 analysis_run_id BIGINT REFERENCES rc2.economy_analysis_runs(id) ON DELETE SET NULL,
 review_status TEXT NOT NULL DEFAULT 'pending'
  CHECK(review_status IN ('pending','approved','rejected','needs_revision')),
 reviewer_reference TEXT,
 reviewed_at TIMESTAMPTZ,
 decision_summary TEXT,
 decision_data JSONB NOT NULL DEFAULT '{}'::jsonb,
 CHECK(reviewed_at IS NULL OR review_status <> 'pending')
);

-- Analytical controls:
-- A. Never insert, update or delete wallets/wallet_transactions from analytics jobs.
-- B. Derive currency sources/sinks from existing wallet_transactions and linked financial/reward/shop records.
--    Avoid double-counting the same underlying transaction across linked tables.
-- C. Inventory acquisition and recipe consumption are separate from currency flows; cost valuation
--    must specify whether it is actual paid cost, configured price, or an estimate.
-- D. Keep currencies separate. Do not sum different currency codes without an explicit conversion model.
-- E. Distinguish gross issuance, spending, transfers, refunds and reversals; define net flow explicitly.
-- F. Compare prices only within compatible game versions, currency, quantity and offer conditions.
-- G. Scenario values are hypothetical until approved; they never change live economy_parameters.
-- H. Label observed, estimated and projected results separately. Preserve source snapshots and method.
-- I. Do not infer historical inflation, player wealth distribution or progression speed without source data.
-- J. This schema is a design artifact; validate migrations, calculations and query plans in PostgreSQL.
