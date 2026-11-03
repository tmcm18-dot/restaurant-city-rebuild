-- Restaurant City Rebuild | Phase 2 / Block 26
-- Player product analytics. Reconstruction design, not original Playfish schema.
-- Separate from block 19 operational observability and block 10 simulation metrics.

CREATE TABLE rc2.analytics_event_definitions (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 event_key TEXT NOT NULL,
 schema_version INTEGER NOT NULL DEFAULT 1 CHECK(schema_version > 0),
 event_name TEXT NOT NULL,
 event_category TEXT NOT NULL,
 event_origin TEXT NOT NULL DEFAULT 'server' CHECK(event_origin IN ('client','server','derived','imported')),
 authority_level TEXT NOT NULL DEFAULT 'informational'
   CHECK(authority_level IN ('informational','server_authoritative','derived')),
 payload_schema JSONB NOT NULL DEFAULT '{}'::jsonb,
 privacy_classification TEXT NOT NULL DEFAULT 'pseudonymous'
   CHECK(privacy_classification IN ('non_personal','pseudonymous','restricted')),
 retention_days INTEGER CHECK(retention_days IS NULL OR retention_days > 0),
 definition_status TEXT NOT NULL DEFAULT 'draft'
   CHECK(definition_status IN ('draft','active','deprecated','retired')),
 UNIQUE(event_key,schema_version),
 CHECK(jsonb_typeof(payload_schema)='object')
);

CREATE TABLE rc2.analytics_event_properties (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 event_definition_id BIGINT NOT NULL REFERENCES rc2.analytics_event_definitions(id) ON DELETE CASCADE,
 property_key TEXT NOT NULL,
 value_type TEXT NOT NULL CHECK(value_type IN ('string','integer','number','boolean','timestamp','enum','object')),
 required BOOLEAN NOT NULL DEFAULT false,
 allowed_values TEXT[],
 validation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
 UNIQUE(event_definition_id,property_key)
);

CREATE TABLE rc2.analytics_consent_policies (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 policy_key TEXT NOT NULL,
 policy_version INTEGER NOT NULL CHECK(policy_version > 0),
 purpose_key TEXT NOT NULL,
 jurisdiction_key TEXT,
 consent_required BOOLEAN NOT NULL DEFAULT true,
 default_allowed BOOLEAN NOT NULL DEFAULT false,
 effective_from TIMESTAMPTZ NOT NULL,
 effective_until TIMESTAMPTZ,
 policy_status TEXT NOT NULL DEFAULT 'draft'
   CHECK(policy_status IN ('draft','active','superseded','retired')),
 UNIQUE(policy_key,policy_version,purpose_key),
 CHECK(effective_until IS NULL OR effective_until > effective_from)
);

CREATE TABLE rc2.player_analytics_preferences (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
 policy_id BIGINT NOT NULL REFERENCES rc2.analytics_consent_policies(id) ON DELETE RESTRICT,
 consent_status TEXT NOT NULL CHECK(consent_status IN ('granted','denied','withdrawn','not_requested')),
 captured_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 effective_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 source_channel TEXT NOT NULL DEFAULT 'unknown',
 policy_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
 UNIQUE(player_id,policy_id,effective_at)
);

CREATE INDEX idx_analytics_preferences_player
 ON rc2.player_analytics_preferences(player_id,effective_at DESC);

CREATE TABLE rc2.analytics_sessions (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 subject_key CHAR(64) NOT NULL,
 player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
 client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
 game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
 client_build_id BIGINT REFERENCES rc2.client_build_registrations(id) ON DELETE SET NULL,
 platform_key TEXT,
 locale_key TEXT,
 session_started_at TIMESTAMPTZ NOT NULL,
 session_ended_at TIMESTAMPTZ,
 end_reason TEXT,
 consent_policy_id BIGINT REFERENCES rc2.analytics_consent_policies(id) ON DELETE SET NULL,
 session_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
 UNIQUE(subject_key,session_started_at),
 CHECK(session_ended_at IS NULL OR session_ended_at >= session_started_at)
);

CREATE TABLE rc2.analytics_event_batches (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 source_key TEXT NOT NULL,
 idempotency_key TEXT NOT NULL,
 checksum_sha256 CHAR(64) NOT NULL,
 received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 batch_status TEXT NOT NULL DEFAULT 'received'
   CHECK(batch_status IN ('received','validated','partially_accepted','rejected','processed','quarantined')),
 declared_count INTEGER CHECK(declared_count IS NULL OR declared_count >= 0),
 accepted_count INTEGER NOT NULL DEFAULT 0 CHECK(accepted_count >= 0),
 rejected_count INTEGER NOT NULL DEFAULT 0 CHECK(rejected_count >= 0),
 UNIQUE(source_key,idempotency_key),
 CHECK(declared_count IS NULL OR accepted_count + rejected_count <= declared_count)
);

CREATE TABLE rc2.analytics_events (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 event_definition_id BIGINT NOT NULL REFERENCES rc2.analytics_event_definitions(id) ON DELETE RESTRICT,
 analytics_session_id BIGINT REFERENCES rc2.analytics_sessions(id) ON DELETE SET NULL,
 batch_id BIGINT REFERENCES rc2.analytics_event_batches(id) ON DELETE SET NULL,
 subject_key CHAR(64),
 player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
 game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
 occurred_at TIMESTAMPTZ NOT NULL,
 received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 event_sequence BIGINT CHECK(event_sequence IS NULL OR event_sequence >= 0),
 event_idempotency_key TEXT,
 event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
 event_source TEXT NOT NULL DEFAULT 'server' CHECK(event_source IN ('client','server','derived','imported')),
 ingestion_status TEXT NOT NULL DEFAULT 'accepted'
   CHECK(ingestion_status IN ('accepted','quarantined','rejected','redacted')),
 UNIQUE(event_source,event_idempotency_key),
 CHECK(jsonb_typeof(event_payload)='object')
);

CREATE INDEX idx_analytics_events_type_time
 ON rc2.analytics_events(event_definition_id,occurred_at DESC);
CREATE INDEX idx_analytics_events_subject_time
 ON rc2.analytics_events(subject_key,occurred_at DESC) WHERE subject_key IS NOT NULL;

CREATE TABLE rc2.analytics_daily_metrics (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 metric_date DATE NOT NULL,
 metric_key TEXT NOT NULL,
 game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE SET NULL,
 platform_key TEXT,
 locale_key TEXT,
 cohort_key TEXT,
 metric_value NUMERIC(24,6) NOT NULL,
 denominator_value NUMERIC(24,6),
 distinct_subject_count BIGINT CHECK(distinct_subject_count IS NULL OR distinct_subject_count >= 0),
 calculation_version INTEGER NOT NULL DEFAULT 1 CHECK(calculation_version > 0),
 dimensions JSONB NOT NULL DEFAULT '{}'::jsonb,
 calculated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 CHECK(denominator_value IS NULL OR denominator_value >= 0),
 CHECK(jsonb_typeof(dimensions)='object')
);

CREATE INDEX idx_analytics_daily_metric_lookup
 ON rc2.analytics_daily_metrics(metric_key,metric_date DESC);

CREATE TABLE rc2.analytics_funnel_definitions (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 funnel_key TEXT NOT NULL,
 funnel_version INTEGER NOT NULL DEFAULT 1 CHECK(funnel_version > 0),
 funnel_name TEXT NOT NULL,
 conversion_window_seconds INTEGER CHECK(conversion_window_seconds IS NULL OR conversion_window_seconds > 0),
 identity_scope TEXT NOT NULL DEFAULT 'subject' CHECK(identity_scope IN ('subject','analytics_session')),
 funnel_status TEXT NOT NULL DEFAULT 'draft' CHECK(funnel_status IN ('draft','active','deprecated','retired')),
 UNIQUE(funnel_key,funnel_version)
);

CREATE TABLE rc2.analytics_funnel_steps (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 funnel_definition_id BIGINT NOT NULL REFERENCES rc2.analytics_funnel_definitions(id) ON DELETE CASCADE,
 step_number INTEGER NOT NULL CHECK(step_number > 0),
 step_key TEXT NOT NULL,
 event_definition_id BIGINT NOT NULL REFERENCES rc2.analytics_event_definitions(id) ON DELETE RESTRICT,
 step_conditions JSONB NOT NULL DEFAULT '{}'::jsonb,
 UNIQUE(funnel_definition_id,step_number),
 UNIQUE(funnel_definition_id,step_key)
);

CREATE TABLE rc2.analytics_funnel_runs (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 funnel_definition_id BIGINT NOT NULL REFERENCES rc2.analytics_funnel_definitions(id) ON DELETE RESTRICT,
 subject_key CHAR(64),
 analytics_session_id BIGINT REFERENCES rc2.analytics_sessions(id) ON DELETE SET NULL,
 entered_at TIMESTAMPTZ NOT NULL,
 completed_at TIMESTAMPTZ,
 last_step_number INTEGER NOT NULL DEFAULT 0 CHECK(last_step_number >= 0),
 run_status TEXT NOT NULL DEFAULT 'in_progress'
   CHECK(run_status IN ('in_progress','converted','dropped','expired','invalidated')),
 CHECK(completed_at IS NULL OR completed_at >= entered_at)
);

CREATE TABLE rc2.analytics_cohort_definitions (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 cohort_key TEXT NOT NULL,
 cohort_version INTEGER NOT NULL DEFAULT 1 CHECK(cohort_version > 0),
 cohort_name TEXT NOT NULL,
 cohort_type TEXT NOT NULL,
 definition_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
 cohort_status TEXT NOT NULL DEFAULT 'draft' CHECK(cohort_status IN ('draft','active','retired')),
 UNIQUE(cohort_key,cohort_version)
);

CREATE TABLE rc2.analytics_cohort_memberships (
 cohort_definition_id BIGINT NOT NULL REFERENCES rc2.analytics_cohort_definitions(id) ON DELETE CASCADE,
 subject_key CHAR(64) NOT NULL,
 membership_started_at TIMESTAMPTZ NOT NULL,
 membership_ended_at TIMESTAMPTZ,
 PRIMARY KEY(cohort_definition_id,subject_key,membership_started_at),
 CHECK(membership_ended_at IS NULL OR membership_ended_at > membership_started_at)
);

CREATE TABLE rc2.analytics_data_quality_checks (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 check_key TEXT NOT NULL,
 checked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
 check_status TEXT NOT NULL CHECK(check_status IN ('passed','warning','failed','inconclusive')),
 checked_scope JSONB NOT NULL DEFAULT '{}'::jsonb,
 observed_count BIGINT,
 failure_count BIGINT,
 details JSONB NOT NULL DEFAULT '{}'::jsonb,
 CHECK(observed_count IS NULL OR observed_count >= 0),
 CHECK(failure_count IS NULL OR failure_count >= 0),
 CHECK(failure_count IS NULL OR observed_count IS NULL OR failure_count <= observed_count)
);

CREATE TABLE rc2.analytics_retention_jobs (
 id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 job_key TEXT NOT NULL,
 target_table TEXT NOT NULL,
 retention_days INTEGER NOT NULL CHECK(retention_days > 0),
 action_type TEXT NOT NULL CHECK(action_type IN ('delete','anonymize','aggregate_then_delete','quarantine')),
 job_status TEXT NOT NULL DEFAULT 'draft' CHECK(job_status IN ('draft','active','paused','retired')),
 last_started_at TIMESTAMPTZ,
 last_completed_at TIMESTAMPTZ,
 last_affected_rows BIGINT CHECK(last_affected_rows IS NULL OR last_affected_rows >= 0),
 UNIQUE(job_key,target_table),
 CHECK(last_completed_at IS NULL OR (last_started_at IS NOT NULL AND last_completed_at >= last_started_at))
);

-- subject_key must be generated with keyed pseudonymization; keep any identity mapping separately.
-- Do not collect chat text, credentials, payment data, contact details or precise location.
-- Client events are behavioral signals; validate economy/rewards/progression against server ledgers.
-- Consent and retention policies require current legal review; they do not describe the historical game.
-- Define DAU/WAU/MAU and D1/D7/D30 windows, timezone, eligibility and denominators explicitly.
-- Inactivity is not proof of churn. Use it only as a documented proxy.
-- Reuse block 22 feature flags for any future experiments; do not seed invented experiments.
-- This schema is a design artifact; validate dependencies, permissions and queries in PostgreSQL.
