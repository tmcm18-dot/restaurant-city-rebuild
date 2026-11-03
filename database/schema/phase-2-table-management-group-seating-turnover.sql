-- Restaurant City Rebuild
-- Phase 2 / Block 34: table management, optional party grouping and seat turnover.
-- Proposed reconstruction extension. It does not assert undocumented historical rules.
-- Dependencies: blocks 3, 29 and 33.
-- IMPORTANT: actor_reservations remains the authoritative exclusive resource lock.

CREATE TABLE rc2.customer_seating_groups (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_session_id BIGINT NOT NULL
    REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  group_key TEXT NOT NULL,
  group_status TEXT NOT NULL DEFAULT 'forming'
    CHECK (group_status IN ('forming','queued','called','seated','completed','split','cancelled','unknown')),
  formed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  closed_at TIMESTAMPTZ,
  grouping_method TEXT NOT NULL DEFAULT 'explicit',
  group_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(restaurant_session_id, group_key),
  CHECK (closed_at IS NULL OR closed_at >= formed_at)
);

CREATE TABLE rc2.customer_seating_group_members (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  seating_group_id BIGINT NOT NULL
    REFERENCES rc2.customer_seating_groups(id) ON DELETE CASCADE,
  customer_visit_id BIGINT NOT NULL
    REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  membership_status TEXT NOT NULL DEFAULT 'active'
    CHECK (membership_status IN ('active','removed','transferred','unknown')),
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  left_at TIMESTAMPTZ,
  membership_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (left_at IS NULL OR left_at >= joined_at)
);

CREATE UNIQUE INDEX uq_active_customer_seating_group_member
  ON rc2.customer_seating_group_members(customer_visit_id)
  WHERE membership_status = 'active';

CREATE INDEX idx_seating_group_members_group
  ON rc2.customer_seating_group_members(seating_group_id, membership_status);

CREATE TABLE rc2.restaurant_table_assignments (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  seating_group_id BIGINT NOT NULL
    REFERENCES rc2.customer_seating_groups(id) ON DELETE RESTRICT,
  service_station_id BIGINT NOT NULL
    REFERENCES rc2.service_stations(id) ON DELETE RESTRICT,
  reservation_id BIGINT NOT NULL UNIQUE
    REFERENCES rc2.actor_reservations(id) ON DELETE RESTRICT,
  assignment_status TEXT NOT NULL DEFAULT 'reserved'
    CHECK (assignment_status IN ('reserved','seated','released','cancelled','expired','disputed')),
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  seated_at TIMESTAMPTZ,
  released_at TIMESTAMPTZ,
  assignment_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (seated_at IS NULL OR seated_at >= assigned_at),
  CHECK (released_at IS NULL OR released_at >= assigned_at),
  CHECK (released_at IS NULL OR seated_at IS NULL OR released_at >= seated_at)
);

CREATE UNIQUE INDEX uq_active_table_assignment_per_group
  ON rc2.restaurant_table_assignments(seating_group_id)
  WHERE assignment_status IN ('reserved','seated');

CREATE UNIQUE INDEX uq_active_table_assignment_per_station
  ON rc2.restaurant_table_assignments(service_station_id)
  WHERE assignment_status IN ('reserved','seated');

CREATE INDEX idx_table_assignments_station_time
  ON rc2.restaurant_table_assignments(service_station_id, assigned_at DESC);

CREATE TABLE rc2.restaurant_table_turnover_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  table_assignment_id BIGINT NOT NULL
    REFERENCES rc2.restaurant_table_assignments(id) ON DELETE RESTRICT,
  event_key TEXT NOT NULL
    CHECK (event_key IN ('reserved','group_arrived','seated','member_added','member_removed',
                         'group_split','service_started','service_completed','table_vacated',
                         'cleaning_started','cleaning_completed','released','reassigned','other')),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  actor_type TEXT CHECK (actor_type IS NULL OR actor_type IN ('customer','employee','system')),
  actor_id BIGINT,
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE
);

CREATE INDEX idx_table_turnover_assignment_time
  ON rc2.restaurant_table_turnover_events(table_assignment_id, occurred_at);

-- Invariants and implementation requirements:
-- 1. A seating group is an optional operational grouping of distinct customer_visits.
--    Do not infer that one customer_visit represents a party or a historical party size.
-- 2. Group size is derived from active membership at a specified timestamp; no fixed capacity,
--    seat count, party-size limit or table-combination rule is encoded here.
-- 3. service_stations(station_type='table') identifies the table station. A trigger/service
--    must verify station_type, restaurant/session ownership and that the station is usable.
-- 4. reservation_id must reference an active actor_reservations row whose resource_type/key
--    locks that same table. The reservation remains the single source of truth for exclusivity.
--    The reservation actor should represent the group through a documented server-side mapping;
--    do not silently reinterpret customer actor IDs as group IDs.
-- 5. customer_queue_seating_links remains the one-visit/one-reservation link from block 33.
--    Do not create duplicate links for group members against the same reservation; use this
--    group assignment and membership model for multi-visit seating.
-- 6. A visit may belong to at most one active group. Splits/transfers must close old membership
--    and create new membership records transactionally.
-- 7. Turnover durations are derived from event timestamps with explicit definitions. Do not
--    assume cleaning phases, mandatory cleaning, or automatic reassignment existed historically.
-- 8. Releasing an assignment must release/cancel its actor_reservations lock atomically.
--    Enforce state transitions and prevent an active assignment with a released reservation.
-- 9. Do not mutate queue position, service outcome, satisfaction, popularity or demand directly
--    from table turnover events; derive downstream metrics in versioned projections.
-- 10. This DDL is not executed. Validate migration order, partial indexes, concurrent allocation,
--     cross-session constraints and transactional invariants in PostgreSQL before runtime use.
