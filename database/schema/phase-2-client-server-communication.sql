-- Restaurant City Rebuild
-- Phase 2 / Block 11: client-server communication, API contracts and synchronization.
-- Transport-neutral reconstruction model. Reuses players, auth identities, restaurants,
-- sessions, simulation tasks, lifecycle events and authoritative domain ledgers.
-- This is not a claim about the original Playfish endpoint names or wire protocol.

CREATE TABLE rc2.api_contract_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  contract_key TEXT NOT NULL,
  contract_version TEXT NOT NULL,
  compatibility_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  supported_capabilities JSONB NOT NULL DEFAULT '[]'::jsonb,
  contract_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (contract_status IN ('draft','active','deprecated','retired')),
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  published_at TIMESTAMPTZ,
  UNIQUE(game_version_id, contract_key, contract_version)
);

CREATE TABLE rc2.client_build_registrations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  client_build_key TEXT NOT NULL,
  platform TEXT NOT NULL,
  build_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  first_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ,
  build_status TEXT NOT NULL DEFAULT 'allowed'
    CHECK (build_status IN ('allowed','restricted','blocked','retired')),
  UNIQUE(game_version_id, client_build_key, platform),
  CHECK (last_seen_at IS NULL OR last_seen_at >= first_seen_at)
);

CREATE TABLE rc2.player_client_sessions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  auth_identity_id BIGINT REFERENCES rc2.player_auth_identities(id) ON DELETE SET NULL,
  client_build_id BIGINT REFERENCES rc2.client_build_registrations(id) ON DELETE SET NULL,
  session_token_hash CHAR(64) NOT NULL UNIQUE,
  token_hash_algorithm TEXT NOT NULL DEFAULT 'sha256',
  device_key TEXT,
  platform TEXT,
  granted_scopes TEXT[] NOT NULL DEFAULT '{}',
  session_status TEXT NOT NULL DEFAULT 'active'
    CHECK (session_status IN ('active','expired','revoked','compromised')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  session_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (expires_at > created_at),
  CHECK (last_seen_at IS NULL OR last_seen_at >= created_at),
  CHECK (revoked_at IS NULL OR revoked_at >= created_at)
);

CREATE INDEX idx_player_client_sessions_player
  ON rc2.player_client_sessions(player_id, session_status, expires_at);

CREATE TABLE rc2.api_command_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  api_contract_version_id BIGINT NOT NULL REFERENCES rc2.api_contract_versions(id) ON DELETE CASCADE,
  command_key TEXT NOT NULL,
  command_version INTEGER NOT NULL DEFAULT 1 CHECK (command_version >= 1),
  required_scope TEXT,
  payload_schema JSONB NOT NULL DEFAULT '{}'::jsonb,
  validation_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  mutates_state BOOLEAN NOT NULL DEFAULT true,
  requires_idempotency BOOLEAN NOT NULL DEFAULT true,
  command_status TEXT NOT NULL DEFAULT 'active'
    CHECK (command_status IN ('draft','active','deprecated','disabled')),
  UNIQUE(api_contract_version_id, command_key, command_version)
);

CREATE TABLE rc2.api_command_receipts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  command_definition_id BIGINT NOT NULL REFERENCES rc2.api_command_definitions(id),
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE SET NULL,
  restaurant_session_id BIGINT REFERENCES rc2.restaurant_sessions(id) ON DELETE SET NULL,
  client_request_id TEXT NOT NULL,
  idempotency_key TEXT NOT NULL,
  payload_sha256 CHAR(64) NOT NULL,
  command_status TEXT NOT NULL DEFAULT 'received'
    CHECK (command_status IN ('received','validated','processing','succeeded','rejected','failed','expired')),
  received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  response_code TEXT,
  response_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  result_reference_type TEXT,
  result_reference_key TEXT,
  UNIQUE(player_id, idempotency_key),
  UNIQUE(player_id, client_request_id),
  CHECK (completed_at IS NULL OR completed_at >= received_at)
);

CREATE INDEX idx_api_command_receipts_status
  ON rc2.api_command_receipts(command_status, received_at);

CREATE INDEX idx_api_command_receipts_restaurant
  ON rc2.api_command_receipts(restaurant_id, received_at DESC);

CREATE TABLE rc2.server_event_streams (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  stream_scope TEXT NOT NULL
    CHECK (stream_scope IN ('player','restaurant','restaurant_session','social','system')),
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE CASCADE,
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  restaurant_session_id BIGINT REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  stream_key TEXT NOT NULL UNIQUE,
  next_sequence BIGINT NOT NULL DEFAULT 1 CHECK (next_sequence >= 1),
  stream_status TEXT NOT NULL DEFAULT 'active'
    CHECK (stream_status IN ('active','archived','disabled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (
    (stream_scope = 'player' AND player_id IS NOT NULL) OR
    (stream_scope = 'restaurant' AND restaurant_id IS NOT NULL) OR
    (stream_scope = 'restaurant_session' AND restaurant_session_id IS NOT NULL) OR
    (stream_scope IN ('social','system'))
  )
);

CREATE TABLE rc2.server_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  stream_id BIGINT NOT NULL REFERENCES rc2.server_event_streams(id) ON DELETE CASCADE,
  sequence_number BIGINT NOT NULL CHECK (sequence_number >= 1),
  event_key TEXT NOT NULL,
  event_version INTEGER NOT NULL DEFAULT 1 CHECK (event_version >= 1),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  source_command_receipt_id BIGINT REFERENCES rc2.api_command_receipts(id) ON DELETE SET NULL,
  actor_type TEXT NOT NULL DEFAULT 'system'
    CHECK (actor_type IN ('player','customer','employee','system','worker')),
  actor_id BIGINT,
  entity_type TEXT,
  entity_key TEXT,
  event_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(stream_id, sequence_number)
);

CREATE INDEX idx_server_events_stream_sequence
  ON rc2.server_events(stream_id, sequence_number);

CREATE TABLE rc2.client_sync_cursors (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  client_session_id BIGINT NOT NULL REFERENCES rc2.player_client_sessions(id) ON DELETE CASCADE,
  stream_id BIGINT NOT NULL REFERENCES rc2.server_event_streams(id) ON DELETE CASCADE,
  last_applied_sequence BIGINT NOT NULL DEFAULT 0 CHECK (last_applied_sequence >= 0),
  last_acknowledged_sequence BIGINT NOT NULL DEFAULT 0 CHECK (last_acknowledged_sequence >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(client_session_id, stream_id),
  CHECK (last_acknowledged_sequence <= last_applied_sequence)
);

CREATE TABLE rc2.client_sync_batches (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  client_session_id BIGINT NOT NULL REFERENCES rc2.player_client_sessions(id) ON DELETE CASCADE,
  stream_id BIGINT NOT NULL REFERENCES rc2.server_event_streams(id) ON DELETE CASCADE,
  from_sequence BIGINT NOT NULL CHECK (from_sequence >= 0),
  to_sequence BIGINT NOT NULL CHECK (to_sequence >= from_sequence),
  batch_status TEXT NOT NULL DEFAULT 'issued'
    CHECK (batch_status IN ('issued','acknowledged','expired','rejected')),
  issued_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  acknowledged_at TIMESTAMPTZ,
  batch_checksum_sha256 CHAR(64),
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (acknowledged_at IS NULL OR acknowledged_at >= issued_at)
);

CREATE TABLE rc2.api_conflict_records (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  command_receipt_id BIGINT REFERENCES rc2.api_command_receipts(id) ON DELETE SET NULL,
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE SET NULL,
  entity_type TEXT NOT NULL,
  entity_key TEXT NOT NULL,
  conflict_type TEXT NOT NULL
    CHECK (conflict_type IN ('stale_version','duplicate_action','ownership','invalid_transition',
      'insufficient_state','concurrent_update','unsupported_contract','other')),
  client_revision TEXT,
  server_revision TEXT,
  conflict_status TEXT NOT NULL DEFAULT 'open'
    CHECK (conflict_status IN ('open','resolved_client','resolved_server','rejected','ignored')),
  conflict_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  resolution_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  detected_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at TIMESTAMPTZ,
  CHECK (resolved_at IS NULL OR resolved_at >= detected_at)
);

CREATE INDEX idx_api_conflicts_open
  ON rc2.api_conflict_records(conflict_status, detected_at DESC);

CREATE TABLE rc2.api_request_audit (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  request_id TEXT NOT NULL UNIQUE,
  route_key TEXT NOT NULL,
  http_method TEXT,
  contract_version TEXT,
  request_received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  response_sent_at TIMESTAMPTZ,
  response_status INTEGER,
  outcome_code TEXT,
  latency_ms INTEGER CHECK (latency_ms IS NULL OR latency_ms >= 0),
  source_ip_hash CHAR(64),
  request_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (response_sent_at IS NULL OR response_sent_at >= request_received_at)
);

CREATE INDEX idx_api_request_audit_player_time
  ON rc2.api_request_audit(player_id, request_received_at DESC);

-- Application/security invariants:
-- 1. Store only token hashes; raw bearer tokens are returned once and never persisted.
-- 2. Verify session status, expiry, player status, build compatibility and required scope
--    on every protected request. Revocation must take effect server-side.
-- 3. A player may mutate only restaurants/resources they own or are explicitly authorized to use.
-- 4. Validate payload schema, active game-version rules and legal state transitions on the server.
-- 5. Reuse an idempotency key only for the same authenticated player and identical payload hash;
--    a different payload with the same key is a conflict, not a second execution.
-- 6. Command receipt, domain mutation, ledger writes and emitted server events must commit
--    atomically through a transactional outbox or equivalent reliable publication mechanism.
-- 7. Allocate stream sequence numbers transactionally; clients must tolerate duplicate delivery
--    and apply events in sequence without skipping gaps.
-- 8. Acknowledgement advances only after the client has durably applied the event batch.
-- 9. Client state is a cache/projection. Server state, domain ledgers and event history prevail.
-- 10. Resolve stale writes with explicit revisions/conflict policy; never silently overwrite.
-- 11. Do not trust client-provided price, balance, reward, XP, stock, customer outcome or rank.
-- 12. Apply rate limits, payload-size limits, replay protection, TLS and secret rotation at the
--     API gateway/service layer; do not store raw credentials or sensitive payloads in audit logs.
-- 13. Redact authentication headers, tokens, personal data and payment secrets from diagnostics.
-- 14. This schema is a design artifact; validate migration order, constraints and transaction
--     behavior in PostgreSQL before implementation.
