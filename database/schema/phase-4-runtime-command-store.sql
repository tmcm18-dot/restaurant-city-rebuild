-- Phase 4 runtime command/event persistence for the independent reconstruction.
-- Additive migration. These tables belong to the independent reconstruction runtime.
-- They do not claim to reproduce the original Playfish persistence model.

CREATE TABLE IF NOT EXISTS rc2.reconstruction_sessions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  session_status TEXT NOT NULL DEFAULT 'active'
    CHECK (session_status IN ('active','closed','suspended')),
  state_version BIGINT NOT NULL DEFAULT 0 CHECK (state_version >= 0),
  state_payload JSONB NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_reconstruction_sessions_player
  ON rc2.reconstruction_sessions(player_id, updated_at DESC);

CREATE TABLE IF NOT EXISTS rc2.runtime_command_receipts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.reconstruction_sessions(id) ON DELETE CASCADE,
  command_id TEXT NOT NULL CHECK (length(command_id) BETWEEN 1 AND 200),
  command_type TEXT NOT NULL CHECK (length(command_type) BETWEEN 1 AND 120),
  actor_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  payload_sha256 CHAR(64) NOT NULL CHECK (payload_sha256 ~ '^[0-9a-f]{64}$'),
  command_status TEXT NOT NULL CHECK (command_status IN ('accepted','rejected')),
  result_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  UNIQUE(session_id, command_id),
  CHECK (completed_at IS NULL OR completed_at >= received_at)
);

CREATE INDEX IF NOT EXISTS idx_runtime_command_receipts_session_time
  ON rc2.runtime_command_receipts(session_id, received_at DESC);

CREATE TABLE IF NOT EXISTS rc2.runtime_domain_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.reconstruction_sessions(id) ON DELETE CASCADE,
  event_sequence BIGINT NOT NULL CHECK (event_sequence >= 1),
  command_id TEXT NOT NULL,
  event_type TEXT NOT NULL CHECK (length(event_type) BETWEEN 1 AND 160),
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(session_id, event_sequence),
  UNIQUE(session_id, command_id, event_type),
  FOREIGN KEY(session_id, command_id)
    REFERENCES rc2.runtime_command_receipts(session_id, command_id)
    ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_runtime_domain_events_session_sequence
  ON rc2.runtime_domain_events(session_id, event_sequence);

COMMENT ON TABLE rc2.runtime_command_receipts IS
  'Idempotency receipts for commands processed by the independent reconstruction runtime.';
COMMENT ON TABLE rc2.runtime_domain_events IS
  'Append-only domain event stream for reconstruction sessions; not original Playfish storage.';


-- Periodic durable snapshots complement the current session state and append-only event stream.
CREATE TABLE IF NOT EXISTS rc2.reconstruction_snapshots (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.reconstruction_sessions(id) ON DELETE CASCADE,
  state_version BIGINT NOT NULL CHECK (state_version >= 0),
  state_payload JSONB NOT NULL,
  state_sha256 CHAR(64) NOT NULL CHECK (state_sha256 ~ '^[0-9a-f]{64}$'),
  snapshot_reason TEXT NOT NULL DEFAULT 'periodic'
    CHECK (snapshot_reason IN ('initial','periodic')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(session_id,state_version)
);
CREATE INDEX IF NOT EXISTS idx_reconstruction_snapshots_session_version
  ON rc2.reconstruction_snapshots(session_id,state_version DESC);
COMMENT ON TABLE rc2.reconstruction_snapshots IS
  'Periodic state checkpoints for the independent reconstruction runtime; not original Playfish persistence.';
