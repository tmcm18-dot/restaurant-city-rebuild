-- Restaurant City Rebuild
-- Phase 2 / Block 33: restaurant capacity, admission, queues and seating links.
-- Proposed reconstruction schema; historical capacity rules require versioned evidence.

CREATE TABLE rc2.restaurant_capacity_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  profile_key TEXT NOT NULL,
  profile_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (profile_status IN ('draft','active','retired')),
  capacity_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  admission_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  queue_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  max_occupants INTEGER CHECK (max_occupants IS NULL OR max_occupants >= 0),
  max_waiting_customers INTEGER CHECK (max_waiting_customers IS NULL OR max_waiting_customers >= 0),
  effective_from TIMESTAMPTZ,
  effective_until TIMESTAMPTZ,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  UNIQUE(game_version_id, restaurant_id, profile_key),
  CHECK (effective_until IS NULL OR effective_from IS NULL OR effective_until > effective_from)
);

CREATE TABLE rc2.restaurant_session_capacity_profiles (
  restaurant_session_id BIGINT PRIMARY KEY
    REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  capacity_profile_id BIGINT NOT NULL
    REFERENCES rc2.restaurant_capacity_profiles(id) ON DELETE RESTRICT,
  applied_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  applied_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.customer_queue_entries (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_visit_id BIGINT NOT NULL UNIQUE
    REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  restaurant_session_id BIGINT NOT NULL
    REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  queue_key TEXT NOT NULL DEFAULT 'main',
  queue_status TEXT NOT NULL DEFAULT 'waiting'
    CHECK (queue_status IN ('waiting','called','seated','served','left','cancelled','rejected')),
  queue_position INTEGER CHECK (queue_position IS NULL OR queue_position > 0),
  priority_value INTEGER NOT NULL DEFAULT 0,
  joined_at TIMESTAMPTZ NOT NULL,
  called_at TIMESTAMPTZ,
  seated_at TIMESTAMPTZ,
  left_at TIMESTAMPTZ,
  entry_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (called_at IS NULL OR called_at >= joined_at),
  CHECK (seated_at IS NULL OR seated_at >= joined_at),
  CHECK (left_at IS NULL OR left_at >= joined_at)
);

CREATE INDEX idx_customer_queue_order
  ON rc2.customer_queue_entries(restaurant_session_id, queue_key, queue_status, priority_value DESC, joined_at);

CREATE TABLE rc2.customer_queue_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  queue_entry_id BIGINT NOT NULL
    REFERENCES rc2.customer_queue_entries(id) ON DELETE CASCADE,
  event_key TEXT NOT NULL
    CHECK (event_key IN ('joined','position_changed','called','seated','left','cancelled','rejected','requeued','other')),
  previous_status TEXT,
  new_status TEXT,
  previous_position INTEGER,
  new_position INTEGER,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE
);

CREATE TABLE rc2.customer_queue_seating_links (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  queue_entry_id BIGINT NOT NULL
    REFERENCES rc2.customer_queue_entries(id) ON DELETE CASCADE,
  reservation_id BIGINT NOT NULL
    REFERENCES rc2.actor_reservations(id) ON DELETE RESTRICT,
  service_station_id BIGINT
    REFERENCES rc2.service_stations(id) ON DELETE SET NULL,
  linked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  released_at TIMESTAMPTZ,
  link_status TEXT NOT NULL DEFAULT 'active'
    CHECK (link_status IN ('active','released','cancelled','expired')),
  seating_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (released_at IS NULL OR released_at >= linked_at)
);

CREATE UNIQUE INDEX uq_active_queue_seating_link
  ON rc2.customer_queue_seating_links(queue_entry_id)
  WHERE link_status = 'active';
CREATE UNIQUE INDEX uq_active_seating_reservation_link
  ON rc2.customer_queue_seating_links(reservation_id)
  WHERE link_status = 'active';

CREATE TABLE rc2.restaurant_capacity_observations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_session_id BIGINT NOT NULL
    REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  capacity_profile_id BIGINT
    REFERENCES rc2.restaurant_capacity_profiles(id) ON DELETE SET NULL,
  observed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  seated_customers INTEGER NOT NULL DEFAULT 0 CHECK (seated_customers >= 0),
  waiting_customers INTEGER NOT NULL DEFAULT 0 CHECK (waiting_customers >= 0),
  available_seats INTEGER CHECK (available_seats IS NULL OR available_seats >= 0),
  rejected_customers INTEGER NOT NULL DEFAULT 0 CHECK (rejected_customers >= 0),
  observation_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (observation_status IN ('calculated','provisional','incomplete','invalidated')),
  calculation_method TEXT NOT NULL,
  observation_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_capacity_observations_session_time
  ON rc2.restaurant_capacity_observations(restaurant_session_id, observed_at DESC);

-- Reuse actor_reservations as the authoritative lock for seat/table resources.
-- Reuse service_stations (station_type='table') and navigation_nodes (node_kind='seat')
-- as layout/navigation references; this block does not create duplicate furniture or path data.
-- Queue entries are one-per-visit; customer_visits remains the canonical visit record.
-- Queue positions are snapshots/order hints, not durable identities; serialize updates per queue.
-- Capacity limits, admission policy, table seat counts, party sizes and queue priority are
-- unknown unless supported by evidence for the exact game build.
-- Do not assume one NPC equals one seat or that all table stations are usable seating.
-- Derive wait durations from authoritative timestamps and reconcile with customer_service_outcomes.
-- Never let client-reported occupancy override server-side reservations and visit states.
-- DDL has not been executed; validate migration order, concurrency and reservation consistency.
