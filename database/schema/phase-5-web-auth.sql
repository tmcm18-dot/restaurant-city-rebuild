-- Browser authentication and opaque server-side sessions for the reconstruction BFF.
-- Password hashes use scrypt; raw passwords and session tokens are never persisted.
CREATE TABLE IF NOT EXISTS rc2.web_accounts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL UNIQUE REFERENCES rc2.players(id) ON DELETE CASCADE,
  username TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  account_status TEXT NOT NULL DEFAULT 'active'
    CHECK (account_status IN ('active','disabled')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_login_at TIMESTAMPTZ
);
CREATE UNIQUE INDEX IF NOT EXISTS web_accounts_username_ci_uq
  ON rc2.web_accounts (lower(username));

CREATE TABLE IF NOT EXISTS rc2.web_sessions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  account_id BIGINT NOT NULL REFERENCES rc2.web_accounts(id) ON DELETE CASCADE,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  token_sha256 CHAR(64) NOT NULL UNIQUE,
  csrf_token_sha256 CHAR(64) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ NOT NULL,
  revoked_at TIMESTAMPTZ,
  user_agent_sha256 CHAR(64),
  CHECK (expires_at > created_at)
);
CREATE INDEX IF NOT EXISTS web_sessions_active_player_idx
  ON rc2.web_sessions(player_id, expires_at) WHERE revoked_at IS NULL;


-- Persistent login throttling. Keys are hashes of the normalized username/IP tuple;
-- raw usernames and IP addresses are not stored in this table.
CREATE TABLE IF NOT EXISTS rc2.web_login_rate_limits (
  bucket_key_sha256 CHAR(64) PRIMARY KEY,
  bucket_kind TEXT NOT NULL CHECK (bucket_kind IN ('ip','username')),
  window_started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK (attempts >= 0),
  blocked_until TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS web_login_rate_limits_blocked_idx
  ON rc2.web_login_rate_limits(blocked_until) WHERE blocked_until IS NOT NULL;


-- Persistent throttling for authenticated gameplay writes.
-- The scope is part of the key so session creation and commands have separate budgets.
CREATE TABLE IF NOT EXISTS rc2.web_api_rate_limits (
  bucket_key_sha256 CHAR(64) NOT NULL,
  bucket_kind TEXT NOT NULL CHECK (bucket_kind IN ('player','ip')),
  scope_key TEXT NOT NULL,
  window_started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  requests INTEGER NOT NULL DEFAULT 0 CHECK (requests >= 0),
  blocked_until TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (bucket_key_sha256, scope_key)
);
CREATE INDEX IF NOT EXISTS web_api_rate_limits_blocked_idx
  ON rc2.web_api_rate_limits(blocked_until) WHERE blocked_until IS NOT NULL;
