-- Restaurant City Rebuild
-- Phase 2 / Block 10: simulation lifecycle, scheduling and recovery.
-- Extension-only schema. Reuses restaurant_sessions, simulation_tasks,
-- customer_visits, customer_orders, service_jobs, employee_work_sessions,
-- actor_state_history, inventory snapshots and financial ledgers.
-- Reconstruction design; no unverified historical tick rates or timings are seeded.

CREATE TABLE rc2.simulation_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  profile_key TEXT NOT NULL,
  clock_mode TEXT NOT NULL DEFAULT 'logical'
    CHECK (clock_mode IN ('logical','wall_clock','hybrid','unknown')),
  scheduling_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  customer_arrival_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  task_execution_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  pause_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  close_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, profile_key)
);

CREATE TABLE rc2.restaurant_session_configs (
  session_id BIGINT PRIMARY KEY REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  simulation_profile_id BIGINT NOT NULL REFERENCES rc2.simulation_profiles(id),
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  config_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  random_seed BIGINT,
  logical_time_origin TIMESTAMPTZ,
  configured_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.simulation_clocks (
  session_id BIGINT PRIMARY KEY REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  clock_status TEXT NOT NULL DEFAULT 'stopped'
    CHECK (clock_status IN ('stopped','running','paused','completed','faulted')),
  logical_time TIMESTAMPTZ,
  last_wall_time TIMESTAMPTZ,
  tick_number BIGINT NOT NULL DEFAULT 0 CHECK (tick_number >= 0),
  tick_duration_ms INTEGER CHECK (tick_duration_ms IS NULL OR tick_duration_ms > 0),
  clock_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.simulation_ticks (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  tick_number BIGINT NOT NULL CHECK (tick_number >= 0),
  logical_time TIMESTAMPTZ NOT NULL,
  tick_started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  tick_completed_at TIMESTAMPTZ,
  tick_status TEXT NOT NULL DEFAULT 'started'
    CHECK (tick_status IN ('started','completed','failed','skipped')),
  tasks_claimed INTEGER NOT NULL DEFAULT 0 CHECK (tasks_claimed >= 0),
  tasks_completed INTEGER NOT NULL DEFAULT 0 CHECK (tasks_completed >= 0),
  tick_metrics JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(session_id, tick_number),
  CHECK (tick_completed_at IS NULL OR tick_completed_at >= tick_started_at),
  CHECK (tasks_completed <= tasks_claimed)
);

CREATE INDEX idx_simulation_ticks_session_time
  ON rc2.simulation_ticks(session_id, tick_number DESC);

CREATE TABLE rc2.simulation_task_dependencies (
  task_id BIGINT NOT NULL REFERENCES rc2.simulation_tasks(id) ON DELETE CASCADE,
  depends_on_task_id BIGINT NOT NULL REFERENCES rc2.simulation_tasks(id) ON DELETE CASCADE,
  dependency_type TEXT NOT NULL DEFAULT 'completion'
    CHECK (dependency_type IN ('completion','success','result_key')),
  dependency_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY(task_id, depends_on_task_id),
  CHECK (task_id <> depends_on_task_id)
);

CREATE TABLE rc2.simulation_task_attempts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  task_id BIGINT NOT NULL REFERENCES rc2.simulation_tasks(id) ON DELETE CASCADE,
  attempt_number INTEGER NOT NULL CHECK (attempt_number >= 1),
  attempt_status TEXT NOT NULL DEFAULT 'started'
    CHECK (attempt_status IN ('started','succeeded','retryable_failure','terminal_failure','cancelled','abandoned')),
  worker_key TEXT,
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  finished_at TIMESTAMPTZ,
  error_code TEXT,
  error_detail TEXT,
  result_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(task_id, attempt_number),
  CHECK (finished_at IS NULL OR finished_at >= started_at)
);

CREATE TABLE rc2.simulation_task_leases (
  task_id BIGINT PRIMARY KEY REFERENCES rc2.simulation_tasks(id) ON DELETE CASCADE,
  worker_key TEXT NOT NULL,
  lease_token TEXT NOT NULL UNIQUE,
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  heartbeat_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  lease_expires_at TIMESTAMPTZ NOT NULL,
  released_at TIMESTAMPTZ,
  lease_status TEXT NOT NULL DEFAULT 'active'
    CHECK (lease_status IN ('active','released','expired','revoked')),
  CHECK (lease_expires_at >= acquired_at),
  CHECK (heartbeat_at >= acquired_at),
  CHECK (released_at IS NULL OR released_at >= acquired_at)
);

CREATE INDEX idx_simulation_task_leases_expiry
  ON rc2.simulation_task_leases(lease_status, lease_expires_at);

CREATE TABLE rc2.customer_arrival_batches (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  spawn_profile_id BIGINT REFERENCES rc2.customer_spawn_profiles(id),
  batch_key TEXT NOT NULL,
  scheduled_for TIMESTAMPTZ NOT NULL,
  batch_status TEXT NOT NULL DEFAULT 'scheduled'
    CHECK (batch_status IN ('scheduled','generated','partially_generated','skipped','cancelled')),
  planned_count INTEGER CHECK (planned_count IS NULL OR planned_count >= 0),
  generated_count INTEGER NOT NULL DEFAULT 0 CHECK (generated_count >= 0),
  generation_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  generated_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(session_id, batch_key),
  CHECK (planned_count IS NULL OR generated_count <= planned_count)
);

CREATE INDEX idx_customer_arrival_batches_due
  ON rc2.customer_arrival_batches(session_id, batch_status, scheduled_for);

CREATE TABLE rc2.simulation_state_snapshots (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  tick_number BIGINT NOT NULL CHECK (tick_number >= 0),
  snapshot_type TEXT NOT NULL
    CHECK (snapshot_type IN ('checkpoint','pause','resume','close','recovery','manual')),
  captured_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  state_payload JSONB NOT NULL,
  checksum_sha256 CHAR(64),
  snapshot_schema_version INTEGER NOT NULL DEFAULT 1 CHECK (snapshot_schema_version >= 1),
  notes TEXT,
  UNIQUE(session_id, tick_number, snapshot_type)
);

CREATE INDEX idx_simulation_snapshots_session_time
  ON rc2.simulation_state_snapshots(session_id, captured_at DESC);

CREATE TABLE rc2.simulation_checkpoints (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  snapshot_id BIGINT NOT NULL UNIQUE REFERENCES rc2.simulation_state_snapshots(id),
  checkpoint_number BIGINT NOT NULL CHECK (checkpoint_number >= 1),
  checkpoint_status TEXT NOT NULL DEFAULT 'valid'
    CHECK (checkpoint_status IN ('valid','superseded','corrupt','rejected')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  verified_at TIMESTAMPTZ,
  verification_details JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(session_id, checkpoint_number),
  CHECK (verified_at IS NULL OR verified_at >= created_at)
);

CREATE TABLE rc2.restaurant_session_lifecycle_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  event_key TEXT NOT NULL
    CHECK (event_key IN ('opened','start_requested','started','pause_requested','paused',
      'resume_requested','resumed','close_requested','closing','closed','interrupted',
      'recovery_started','recovered','recovery_failed','faulted')),
  previous_status TEXT,
  next_status TEXT,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  actor_type TEXT NOT NULL DEFAULT 'system'
    CHECK (actor_type IN ('player','system','worker','admin')),
  actor_id BIGINT,
  reason_code TEXT,
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE
);

CREATE INDEX idx_session_lifecycle_time
  ON rc2.restaurant_session_lifecycle_events(session_id, occurred_at);

CREATE TABLE rc2.simulation_session_metrics (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  measured_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  tick_number BIGINT,
  metric_key TEXT NOT NULL,
  metric_value NUMERIC(20,6),
  metric_unit TEXT,
  metric_dimensions JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(session_id, measured_at, metric_key, metric_dimensions)
);

CREATE INDEX idx_simulation_metrics_session_time
  ON rc2.simulation_session_metrics(session_id, measured_at DESC);

-- Required service/transaction invariants:
-- 1. A session uses one immutable config snapshot and one selected game-version profile.
-- 2. The server owns the simulation clock, task ordering, random seed and authoritative state.
-- 3. A tick is committed atomically: state changes, task outcomes and tick completion reconcile.
-- 4. A task may run only when its dependencies are satisfied and its lease is valid.
-- 5. Lease expiry permits recovery; it does not prove that a prior side effect did not occur.
--    Side effects must use idempotency keys and transaction-level deduplication.
-- 6. Pause stops logical-time advancement and new task claims; in-flight work must finish or
--    be safely abandoned/retried according to its task type.
-- 7. Resume restores a verified checkpoint and revalidates leases and due tasks before ticking.
-- 8. Closing stops new arrivals, resolves/cancels pending work by explicit policy, releases
--    reservations, closes employee work sessions and reconciles inventory/financial ledgers.
-- 9. Never infer tick duration, spawn frequency, preparation time, patience or close behavior
--    from this schema. Populate them only from version-scoped evidence.
-- 10. Snapshots are recovery aids, not replacements for append-only event and ledger records.
-- 11. The application must validate that referenced tasks, jobs, visits and sessions belong
--     to the same restaurant/session where the relationship requires it.
-- 12. This file is a design artifact; validate migration order and SQL in PostgreSQL before use.
