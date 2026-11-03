-- Restaurant City Rebuild
-- Phase 2 / Block 31: persistent NPC customer identity and repeat visits.
-- Modern reconstruction proposal. Historical recurring-customer identity is unverified.
-- Reuses customer_visits and customer_service_outcomes; does not duplicate visit records.

CREATE TABLE rc2.customer_identity_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  identity_key TEXT NOT NULL,
  identity_scope TEXT NOT NULL DEFAULT 'restaurant'
    CHECK (identity_scope IN ('restaurant','game_world','simulation_session')),
  first_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  total_visits BIGINT NOT NULL DEFAULT 0 CHECK (total_visits >= 0),
  identity_status TEXT NOT NULL DEFAULT 'active'
    CHECK (identity_status IN ('active','dormant','retired','merged','unknown')),
  identity_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(restaurant_id, identity_key),
  CHECK (last_seen_at >= first_seen_at)
);

CREATE INDEX idx_customer_identity_restaurant_last_seen
  ON rc2.customer_identity_profiles(restaurant_id, last_seen_at DESC);

CREATE TABLE rc2.customer_visit_identity_links (
  customer_visit_id BIGINT PRIMARY KEY
    REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  customer_identity_id BIGINT NOT NULL
    REFERENCES rc2.customer_identity_profiles(id) ON DELETE CASCADE,
  match_method TEXT NOT NULL
    CHECK (match_method IN ('server_assigned','deterministic_key','verified_import','manual_review','unknown')),
  match_confidence NUMERIC(6,5)
    CHECK (match_confidence IS NULL OR match_confidence BETWEEN 0 AND 1),
  linked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  link_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_customer_visit_identity
  ON rc2.customer_visit_identity_links(customer_identity_id, linked_at DESC);

CREATE TABLE rc2.customer_relationship_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  relationship_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  relationship_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, relationship_key)
);

CREATE TABLE rc2.customer_relationship_states (
  customer_identity_id BIGINT NOT NULL
    REFERENCES rc2.customer_identity_profiles(id) ON DELETE CASCADE,
  relationship_definition_id BIGINT NOT NULL
    REFERENCES rc2.customer_relationship_definitions(id) ON DELETE RESTRICT,
  relationship_value NUMERIC(18,6) NOT NULL DEFAULT 0,
  relationship_level INTEGER CHECK (relationship_level IS NULL OR relationship_level >= 0),
  state_key TEXT NOT NULL DEFAULT 'neutral',
  first_qualified_at TIMESTAMPTZ,
  last_updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  state_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(customer_identity_id, relationship_definition_id)
);

CREATE TABLE rc2.customer_relationship_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_identity_id BIGINT NOT NULL
    REFERENCES rc2.customer_identity_profiles(id) ON DELETE CASCADE,
  relationship_definition_id BIGINT
    REFERENCES rc2.customer_relationship_definitions(id) ON DELETE SET NULL,
  customer_visit_id BIGINT
    REFERENCES rc2.customer_visits(id) ON DELETE SET NULL,
  event_key TEXT NOT NULL,
  value_delta NUMERIC(18,6),
  source_type TEXT NOT NULL
    CHECK (source_type IN ('visit','service_outcome','feedback','system_rule','migration','manual_review')),
  source_key TEXT,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE,
  event_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_customer_relationship_events_identity_time
  ON rc2.customer_relationship_events(customer_identity_id, occurred_at DESC);

CREATE TABLE rc2.customer_return_metrics (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  metric_key TEXT NOT NULL,
  period_start TIMESTAMPTZ NOT NULL,
  period_end TIMESTAMPTZ NOT NULL,
  cohort_start TIMESTAMPTZ,
  cohort_end TIMESTAMPTZ,
  return_window_seconds BIGINT CHECK (return_window_seconds IS NULL OR return_window_seconds > 0),
  eligible_customers BIGINT NOT NULL DEFAULT 0 CHECK (eligible_customers >= 0),
  returning_customers BIGINT NOT NULL DEFAULT 0 CHECK (returning_customers >= 0),
  metric_value NUMERIC(20,6),
  calculation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  source_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  calculated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (period_end > period_start),
  CHECK (cohort_end IS NULL OR cohort_start IS NULL OR cohort_end > cohort_start),
  CHECK (returning_customers <= eligible_customers)
);

CREATE INDEX idx_customer_return_metrics_period
  ON rc2.customer_return_metrics(restaurant_id, period_end DESC);

-- Integrity and interpretation requirements:
-- 1. customer_visits remains the canonical visit ledger. Identity links are optional extensions.
-- 2. Do not infer identity from display name, archetype, appearance or customer_type alone.
--    Only stable server-issued identifiers or verified mappings may link visits.
-- 3. A visit may link to at most one persistent identity; an identity may link to many visits.
-- 4. Update identity visit counts and first/last-seen timestamps transactionally and idempotently.
-- 5. Relationship values are generic, version-scoped state; no loyalty points, rewards or perks
--    are implied. Reuse reward_definitions/reward_grants if a verified feature later requires them.
-- 6. Return metrics require an explicit eligible population, observation window, cohort rule,
--    repeat-visit definition and treatment of deleted/merged identities.
-- 7. Do not confuse player retention/session analytics with repeat NPC visits to a restaurant.
-- 8. No historic NPC identity persistence, loyalty tiers, return bonuses or visit thresholds
--    are asserted. Seed none without version-specific evidence.
-- 9. Identity keys must be opaque and non-personal; avoid real-world personal data.
-- 10. Validate FK dependencies, migrations, uniqueness, concurrent visit linking and metric
--     reproducibility in PostgreSQL before implementation.
