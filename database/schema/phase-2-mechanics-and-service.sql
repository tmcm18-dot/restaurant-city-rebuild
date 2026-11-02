-- Restaurant City Rebuild
-- Phase 2 / Block 3: mechanics, navigation, actor states and service workflow.
-- Reconstruction model. Historical values are version-scoped and evidence-backed.
-- Depends on rc2 content and player/restaurant schemas.

CREATE TABLE rc2.mechanic_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  mechanic_key TEXT NOT NULL,
  implementation_status TEXT NOT NULL DEFAULT 'proposed'
    CHECK (implementation_status IN ('observed_in_client','corroborated','proposed','unknown')),
  configuration JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_notes TEXT,
  UNIQUE(game_version_id, mechanic_key)
);

CREATE TABLE rc2.navigation_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  profile_key TEXT NOT NULL,
  algorithm TEXT NOT NULL
    CHECK (algorithm IN ('astar','dijkstra','breadth_first','waypoints','custom','unknown')),
  orthogonal_cost NUMERIC(10,3),
  diagonal_cost NUMERIC(10,3),
  heuristic TEXT,
  diagonal_corner_cutting BOOLEAN NOT NULL DEFAULT false,
  allow_diagonal BOOLEAN NOT NULL DEFAULT true,
  configuration JSONB NOT NULL DEFAULT '{}'::jsonb,
  evidence_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (evidence_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  UNIQUE(game_version_id, profile_key)
);

CREATE TABLE rc2.actor_state_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  actor_type TEXT NOT NULL
    CHECK (actor_type IN ('customer','waiter','chef','employee','system')),
  state_key TEXT NOT NULL,
  display_label TEXT NOT NULL,
  is_terminal BOOLEAN NOT NULL DEFAULT false,
  state_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(game_version_id, actor_type, state_key)
);

CREATE TABLE rc2.actor_state_transitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  from_state_id BIGINT NOT NULL REFERENCES rc2.actor_state_definitions(id) ON DELETE CASCADE,
  to_state_id BIGINT NOT NULL REFERENCES rc2.actor_state_definitions(id) ON DELETE CASCADE,
  trigger_key TEXT NOT NULL,
  guard_expression JSONB NOT NULL DEFAULT '{}'::jsonb,
  action_key TEXT,
  priority SMALLINT NOT NULL DEFAULT 0,
  UNIQUE(from_state_id, to_state_id, trigger_key)
);

CREATE TABLE rc2.actor_state_history (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  actor_type TEXT NOT NULL
    CHECK (actor_type IN ('customer','employee','system')),
  actor_id BIGINT NOT NULL,
  from_state_id BIGINT REFERENCES rc2.actor_state_definitions(id),
  to_state_id BIGINT NOT NULL REFERENCES rc2.actor_state_definitions(id),
  transition_reason TEXT,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_actor_state_history_actor_time
  ON rc2.actor_state_history(actor_type, actor_id, occurred_at DESC);

-- Navigation graph is derived from walkable floor tiles and current obstacles.
CREATE TABLE rc2.navigation_nodes (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  floor_id BIGINT NOT NULL REFERENCES rc2.restaurant_floors(id) ON DELETE CASCADE,
  tile_x SMALLINT NOT NULL,
  tile_y SMALLINT NOT NULL,
  node_kind TEXT NOT NULL DEFAULT 'walkable'
    CHECK (node_kind IN ('walkable','station','entrance','seat','blocked','waypoint')),
  enabled BOOLEAN NOT NULL DEFAULT true,
  UNIQUE(floor_id, tile_x, tile_y)
);

CREATE TABLE rc2.navigation_edges (
  from_node_id BIGINT NOT NULL REFERENCES rc2.navigation_nodes(id) ON DELETE CASCADE,
  to_node_id BIGINT NOT NULL REFERENCES rc2.navigation_nodes(id) ON DELETE CASCADE,
  movement_cost NUMERIC(10,3) NOT NULL CHECK (movement_cost > 0),
  diagonal BOOLEAN NOT NULL DEFAULT false,
  enabled BOOLEAN NOT NULL DEFAULT true,
  PRIMARY KEY(from_node_id, to_node_id),
  CHECK (from_node_id <> to_node_id)
);

CREATE INDEX idx_navigation_edges_destination ON rc2.navigation_edges(to_node_id);

CREATE TABLE rc2.actor_reservations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  resource_type TEXT NOT NULL
    CHECK (resource_type IN ('seat','station','tile','table','other')),
  resource_key TEXT NOT NULL,
  actor_type TEXT NOT NULL CHECK (actor_type IN ('customer','employee','system')),
  actor_id BIGINT NOT NULL,
  reserved_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ,
  released_at TIMESTAMPTZ,
  reservation_status TEXT NOT NULL DEFAULT 'active'
    CHECK (reservation_status IN ('active','released','expired','cancelled')),
  CHECK (expires_at IS NULL OR expires_at >= reserved_at)
);

CREATE UNIQUE INDEX uq_active_actor_reservation
  ON rc2.actor_reservations(resource_type, resource_key)
  WHERE reservation_status = 'active';

CREATE TABLE rc2.service_stations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  placed_item_id BIGINT REFERENCES rc2.placed_items(id) ON DELETE SET NULL,
  station_type TEXT NOT NULL
    CHECK (station_type IN ('kitchen','counter','table','cashier','entrance','other')),
  station_key TEXT NOT NULL,
  station_status TEXT NOT NULL DEFAULT 'available'
    CHECK (station_status IN ('available','busy','offline','blocked')),
  station_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(restaurant_id, station_key)
);

CREATE TABLE rc2.service_jobs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  customer_order_id BIGINT NOT NULL REFERENCES rc2.customer_orders(id) ON DELETE CASCADE,
  recipe_version_id BIGINT NOT NULL REFERENCES rc2.recipe_versions(id),
  assigned_employee_id BIGINT REFERENCES rc2.employees(id),
  station_id BIGINT REFERENCES rc2.service_stations(id),
  job_status TEXT NOT NULL DEFAULT 'queued'
    CHECK (job_status IN ('queued','accepted','preparing','ready','delivering','served','cancelled','failed')),
  queued_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  started_at TIMESTAMPTZ,
  ready_at TIMESTAMPTZ,
  served_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  job_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (started_at IS NULL OR started_at >= queued_at),
  CHECK (ready_at IS NULL OR started_at IS NULL OR ready_at >= started_at),
  CHECK (served_at IS NULL OR ready_at IS NULL OR served_at >= ready_at)
);

CREATE INDEX idx_service_jobs_queue ON rc2.service_jobs(job_status, queued_at);

CREATE TABLE rc2.service_job_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  service_job_id BIGINT NOT NULL REFERENCES rc2.service_jobs(id) ON DELETE CASCADE,
  event_key TEXT NOT NULL,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  actor_type TEXT,
  actor_id BIGINT,
  payload JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.placement_checks (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id),
  floor_id BIGINT NOT NULL REFERENCES rc2.restaurant_floors(id),
  anchor_x SMALLINT NOT NULL,
  anchor_y SMALLINT NOT NULL,
  rotation SMALLINT NOT NULL CHECK (rotation IN (0,90,180,270)),
  validation_status TEXT NOT NULL
    CHECK (validation_status IN ('valid','invalid','pending')),
  failure_codes TEXT[] NOT NULL DEFAULT '{}',
  checked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  request_key TEXT NOT NULL UNIQUE
);

-- Historical reference profile for the inspected 0.9.143a client.
-- This row is a template to seed only after the corresponding game_version exists.
-- Values are scoped to that build and must not be generalized to all releases.
-- Navigation profile observed in the inspected source:
-- algorithm=astar; 8 neighbors; straight cost=10; diagonal cost=14;
-- Manhattan heuristic; diagonal corner-cutting checks are performed.
