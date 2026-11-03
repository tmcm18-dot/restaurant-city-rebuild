-- Restaurant City Rebuild
-- Phase 2 / Block 17: account security, authorization and anti-abuse controls.
-- Extends existing identity/session, command, wallet and inventory ledgers.
-- Security controls below are reconstruction requirements, not claims about historical internals.

CREATE TABLE rc2.security_roles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  role_key TEXT NOT NULL UNIQUE,
  role_name TEXT NOT NULL,
  role_scope TEXT NOT NULL
    CHECK (role_scope IN ('system','player','restaurant','support','moderation')),
  is_privileged BOOLEAN NOT NULL DEFAULT false,
  role_status TEXT NOT NULL DEFAULT 'active'
    CHECK (role_status IN ('active','deprecated','disabled')),
  role_rules JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.security_permissions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  permission_key TEXT NOT NULL UNIQUE,
  permission_area TEXT NOT NULL
    CHECK (permission_area IN ('account','profile','restaurant','inventory','wallet',
      'shop','recipe','social','event','moderation','support','system','other')),
  description TEXT NOT NULL,
  risk_level TEXT NOT NULL DEFAULT 'normal'
    CHECK (risk_level IN ('low','normal','elevated','critical'))
);

CREATE TABLE rc2.security_role_permissions (
  role_id BIGINT NOT NULL REFERENCES rc2.security_roles(id) ON DELETE CASCADE,
  permission_id BIGINT NOT NULL REFERENCES rc2.security_permissions(id) ON DELETE RESTRICT,
  permission_conditions JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(role_id, permission_id)
);

CREATE TABLE rc2.player_role_assignments (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  role_id BIGINT NOT NULL REFERENCES rc2.security_roles(id) ON DELETE RESTRICT,
  granted_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  scope_type TEXT NOT NULL DEFAULT 'player'
    CHECK (scope_type IN ('global','player','restaurant','support_case')),
  scope_key TEXT,
  assigned_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ,
  revoked_at TIMESTAMPTZ,
  assignment_reason TEXT,
  CHECK (expires_at IS NULL OR expires_at > assigned_at),
  CHECK (revoked_at IS NULL OR revoked_at >= assigned_at)
);

CREATE UNIQUE INDEX uq_player_active_role_scope
  ON rc2.player_role_assignments(player_id, role_id, scope_type, COALESCE(scope_key, ''))
  WHERE revoked_at IS NULL;

CREATE TABLE rc2.command_security_policies (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  command_definition_id BIGINT NOT NULL REFERENCES rc2.api_command_definitions(id) ON DELETE CASCADE,
  permission_id BIGINT REFERENCES rc2.security_permissions(id) ON DELETE RESTRICT,
  ownership_rule TEXT NOT NULL DEFAULT 'player_owned'
    CHECK (ownership_rule IN ('player_owned','restaurant_member','explicit_scope','system_only','public_read','custom')),
  require_active_session BOOLEAN NOT NULL DEFAULT true,
  require_recent_auth BOOLEAN NOT NULL DEFAULT false,
  require_idempotency BOOLEAN NOT NULL DEFAULT true,
  rate_limit_policy JSONB NOT NULL DEFAULT '{}'::jsonb,
  validation_policy JSONB NOT NULL DEFAULT '{}'::jsonb,
  policy_status TEXT NOT NULL DEFAULT 'active'
    CHECK (policy_status IN ('draft','active','disabled')),
  UNIQUE(command_definition_id)
);

CREATE TABLE rc2.player_security_factors (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  factor_type TEXT NOT NULL
    CHECK (factor_type IN ('external_provider','email_verification','authenticator','passkey','recovery_code','other')),
  provider_key TEXT,
  external_factor_reference TEXT,
  factor_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (factor_status IN ('pending','active','revoked','expired','failed')),
  enrolled_at TIMESTAMPTZ,
  last_verified_at TIMESTAMPTZ,
  revoked_at TIMESTAMPTZ,
  factor_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (revoked_at IS NULL OR enrolled_at IS NULL OR revoked_at >= enrolled_at)
);

CREATE TABLE rc2.account_recovery_challenges (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  auth_identity_id BIGINT REFERENCES rc2.player_auth_identities(id) ON DELETE SET NULL,
  challenge_type TEXT NOT NULL
    CHECK (challenge_type IN ('identity_relink','account_recovery','email_confirmation','other')),
  challenge_token_hash CHAR(64) NOT NULL UNIQUE,
  token_hash_algorithm TEXT NOT NULL DEFAULT 'sha256',
  challenge_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (challenge_status IN ('pending','verified','consumed','expired','revoked','failed')),
  requested_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ NOT NULL,
  verified_at TIMESTAMPTZ,
  consumed_at TIMESTAMPTZ,
  attempt_count INTEGER NOT NULL DEFAULT 0 CHECK (attempt_count >= 0),
  request_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (expires_at > requested_at),
  CHECK (verified_at IS NULL OR verified_at >= requested_at),
  CHECK (consumed_at IS NULL OR (verified_at IS NOT NULL AND consumed_at >= verified_at))
);

CREATE TABLE rc2.security_audit_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  event_key TEXT NOT NULL,
  event_category TEXT NOT NULL
    CHECK (event_category IN ('authentication','authorization','session','recovery',
      'account_status','permission_change','rate_limit','integrity','moderation','other')),
  outcome TEXT NOT NULL
    CHECK (outcome IN ('success','denied','failed','suspected','reviewed','resolved')),
  severity TEXT NOT NULL DEFAULT 'informational'
    CHECK (severity IN ('informational','low','medium','high','critical')),
  request_id TEXT,
  source_ip_hash CHAR(64),
  event_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.security_risk_signals (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  signal_key TEXT NOT NULL,
  signal_category TEXT NOT NULL
    CHECK (signal_category IN ('authentication','automation','economy','inventory',
      'social','network','client_integrity','other')),
  risk_score NUMERIC(8,3) CHECK (risk_score IS NULL OR (risk_score >= 0 AND risk_score <= 100)),
  confidence TEXT NOT NULL DEFAULT 'provisional'
    CHECK (confidence IN ('confirmed','corroborated','provisional','disputed')),
  signal_status TEXT NOT NULL DEFAULT 'open'
    CHECK (signal_status IN ('open','triaged','dismissed','escalated','resolved')),
  related_request_id TEXT,
  signal_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  detected_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  reviewed_at TIMESTAMPTZ,
  reviewed_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL
);

CREATE TABLE rc2.security_enforcement_actions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  client_session_id BIGINT REFERENCES rc2.player_client_sessions(id) ON DELETE SET NULL,
  action_type TEXT NOT NULL
    CHECK (action_type IN ('revoke_session','temporary_lock','suspend_account',
      'restrict_command','remove_role','require_reauthentication','warning','restore_access','other')),
  action_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (action_status IN ('pending','applied','cancelled','expired','reversed','failed')),
  reason_code TEXT NOT NULL,
  reason_detail TEXT,
  issued_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  related_risk_signal_id BIGINT REFERENCES rc2.security_risk_signals(id) ON DELETE SET NULL,
  issued_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  effective_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  reversed_at TIMESTAMPTZ,
  CHECK (expires_at IS NULL OR expires_at > issued_at),
  CHECK (reversed_at IS NULL OR reversed_at >= issued_at)
);

CREATE TABLE rc2.economy_integrity_cases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  wallet_transaction_id BIGINT REFERENCES rc2.wallet_transactions(id) ON DELETE SET NULL,
  shop_purchase_id BIGINT REFERENCES rc2.shop_purchases(id) ON DELETE SET NULL,
  reward_grant_id BIGINT REFERENCES rc2.reward_grants(id) ON DELETE SET NULL,
  inventory_movement_id BIGINT REFERENCES rc2.inventory_movements(id) ON DELETE SET NULL,
  case_key TEXT NOT NULL UNIQUE,
  detection_type TEXT NOT NULL
    CHECK (detection_type IN ('duplicate_request','balance_mismatch','negative_stock',
      'duplicate_grant','ownership_violation','impossible_transition','rate_anomaly','other')),
  case_status TEXT NOT NULL DEFAULT 'open'
    CHECK (case_status IN ('open','investigating','confirmed','false_positive','resolved','reversed')),
  severity TEXT NOT NULL DEFAULT 'medium'
    CHECK (severity IN ('low','medium','high','critical')),
  observed_value JSONB NOT NULL DEFAULT '{}'::jsonb,
  expected_value JSONB NOT NULL DEFAULT '{}'::jsonb,
  resolution_notes TEXT,
  detected_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at TIMESTAMPTZ,
  reviewed_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  CHECK (resolved_at IS NULL OR resolved_at >= detected_at)
);

CREATE INDEX idx_security_audit_player_time
  ON rc2.security_audit_events(player_id, occurred_at DESC);
CREATE INDEX idx_security_signals_status_time
  ON rc2.security_risk_signals(signal_status, detected_at DESC);
CREATE INDEX idx_security_enforcement_player_status
  ON rc2.security_enforcement_actions(player_id, action_status, issued_at DESC);
CREATE INDEX idx_economy_integrity_status
  ON rc2.economy_integrity_cases(case_status, severity, detected_at DESC);

-- Security invariants requiring application validation:
-- 1. Never store raw passwords, bearer tokens, recovery tokens or MFA secrets in these tables.
-- 2. Enforce least privilege and deny by default; privileged roles require audited assignment.
-- 3. Check player/account status, session expiry/revocation, command scope and ownership on every mutation.
-- 4. The server alone computes wallet balances, inventory quantities, rewards, unlocks and purchase outcomes.
-- 5. Use database transactions/row locks for balance and stock changes; retain immutable ledger history.
-- 6. Same idempotency key + same payload returns the original result; same key + different payload is rejected.
-- 7. Apply rate limits by account, session and operation; do not rely on client-side throttling.
-- 8. Risk signals are investigative indicators, not automatic proof of cheating or grounds for irreversible bans.
-- 9. Enforcement requires reason, audit trail, expiry/reversal path and human review for serious sanctions.
-- 10. Recovery challenges must be high entropy, hashed, single-use, expiring and rate limited.
-- 11. Never log secrets or raw personal identifiers; IP hashes remain sensitive security data and need retention limits.
-- 12. This design has not been executed; validate SQL, migration order and constraints in PostgreSQL.
