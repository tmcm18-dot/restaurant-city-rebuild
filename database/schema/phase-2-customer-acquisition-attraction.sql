-- Restaurant City Rebuild
-- Phase 2 / Block 32: customer acquisition and attribution.
-- Proposed reconstruction schema; historical mechanics are unverified.

CREATE TABLE rc2.customer_acquisition_sources (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  source_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  source_family TEXT NOT NULL CHECK (source_family IN ('organic','social','referral','event','promotion','direct','system','unknown','other')),
  source_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional' CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, source_key)
);

CREATE TABLE rc2.customer_acquisition_campaigns (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  campaign_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  campaign_kind TEXT NOT NULL CHECK (campaign_kind IN ('acquisition','reactivation','awareness','event_attraction','other')),
  campaign_status TEXT NOT NULL DEFAULT 'draft' CHECK (campaign_status IN ('draft','scheduled','active','paused','completed','cancelled','expired')),
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  target_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  attraction_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  linked_promotion_campaign_id BIGINT REFERENCES rc2.promotion_campaigns(id) ON DELETE SET NULL,
  linked_event_version_id BIGINT REFERENCES rc2.event_versions(id) ON DELETE SET NULL,
  verification_status TEXT NOT NULL DEFAULT 'provisional' CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, campaign_key),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at)
);

CREATE TABLE rc2.acquisition_campaign_sources (
  campaign_id BIGINT NOT NULL REFERENCES rc2.customer_acquisition_campaigns(id) ON DELETE CASCADE,
  source_id BIGINT NOT NULL REFERENCES rc2.customer_acquisition_sources(id) ON DELETE RESTRICT,
  source_priority INTEGER NOT NULL DEFAULT 0,
  source_parameters JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(campaign_id, source_id)
);

CREATE TABLE rc2.customer_visit_acquisition_attributions (
  customer_visit_id BIGINT PRIMARY KEY REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  source_id BIGINT REFERENCES rc2.customer_acquisition_sources(id) ON DELETE RESTRICT,
  campaign_id BIGINT REFERENCES rc2.customer_acquisition_campaigns(id) ON DELETE SET NULL,
  spawn_profile_id BIGINT REFERENCES rc2.customer_spawn_profiles(id) ON DELETE SET NULL,
  attribution_method TEXT NOT NULL DEFAULT 'unknown' CHECK (attribution_method IN ('server_event','campaign_token','deterministic_rule','verified_import','manual_review','unknown')),
  attribution_status TEXT NOT NULL DEFAULT 'provisional' CHECK (attribution_status IN ('attributed','unattributed','ambiguous','invalidated','provisional')),
  attributed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  attribution_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (campaign_id IS NULL OR source_id IS NOT NULL)
);

CREATE INDEX idx_visit_acquisition_source ON rc2.customer_visit_acquisition_attributions(source_id, attributed_at DESC);
CREATE INDEX idx_visit_acquisition_campaign ON rc2.customer_visit_acquisition_attributions(campaign_id, attributed_at DESC);

CREATE TABLE rc2.customer_acquisition_metric_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  metric_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  metric_unit TEXT NOT NULL,
  aggregation_rule TEXT NOT NULL CHECK (aggregation_rule IN ('count','sum','rate','ratio','average','custom')),
  calculation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional' CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, metric_key)
);

CREATE TABLE rc2.customer_acquisition_metric_observations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  metric_definition_id BIGINT NOT NULL REFERENCES rc2.customer_acquisition_metric_definitions(id) ON DELETE RESTRICT,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  source_id BIGINT REFERENCES rc2.customer_acquisition_sources(id) ON DELETE RESTRICT,
  campaign_id BIGINT REFERENCES rc2.customer_acquisition_campaigns(id) ON DELETE SET NULL,
  period_start TIMESTAMPTZ NOT NULL,
  period_end TIMESTAMPTZ NOT NULL,
  metric_value NUMERIC(20,6),
  eligible_population BIGINT CHECK (eligible_population IS NULL OR eligible_population >= 0),
  sample_count BIGINT NOT NULL DEFAULT 0 CHECK (sample_count >= 0),
  observation_status TEXT NOT NULL DEFAULT 'provisional' CHECK (observation_status IN ('calculated','provisional','incomplete','invalidated')),
  calculation_method TEXT NOT NULL,
  source_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  calculated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (period_end > period_start)
);

-- customer_visits remains canonical. No historical acquisition channels or campaigns are asserted.
-- Do not infer acquisition from archetype, popularity, spawn weights or customer appearance.
-- A visit is not automatically a newly acquired unique customer; identity/cohort rules are required.
-- Metrics require explicit denominators, windows, deduplication and timezone.
-- No popularity, spawn, wallet, reward or live configuration effects are implied.
-- DDL has not been executed; validate dependencies and migrations in PostgreSQL.
