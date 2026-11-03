-- Restaurant City Rebuild
-- Phase 2 / Block 21: internal game administration and operator tooling.
-- Administrative access reuses security_roles, permissions and player_role_assignments.
-- These tables describe admin workflows; no admin panel or command handlers are deployed.

CREATE TABLE rc2.admin_workspaces (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  workspace_key TEXT NOT NULL UNIQUE,
  workspace_name TEXT NOT NULL,
  workspace_type TEXT NOT NULL
    CHECK (workspace_type IN ('operations','support','moderation','content','economy','analytics','system')),
  environment_key TEXT NOT NULL,
  workspace_status TEXT NOT NULL DEFAULT 'active'
    CHECK (workspace_status IN ('active','read_only','maintenance','retired')),
  workspace_config JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.admin_saved_views (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES rc2.admin_workspaces(id) ON DELETE CASCADE,
  owner_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  view_key TEXT NOT NULL,
  view_name TEXT NOT NULL,
  visibility TEXT NOT NULL DEFAULT 'private'
    CHECK (visibility IN ('private','workspace','shared')),
  filter_definition JSONB NOT NULL DEFAULT '{}'::jsonb,
  column_definition JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(workspace_id, owner_player_id, view_key)
);

CREATE TABLE rc2.admin_support_cases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  case_key TEXT NOT NULL UNIQUE,
  player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE SET NULL,
  assigned_admin_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  case_category TEXT NOT NULL
    CHECK (case_category IN ('account','access','purchase','economy','inventory','restaurant',
      'recipe','event','social','technical','report','other')),
  case_priority TEXT NOT NULL DEFAULT 'normal'
    CHECK (case_priority IN ('low','normal','high','urgent')),
  case_status TEXT NOT NULL DEFAULT 'open'
    CHECK (case_status IN ('open','triaged','in_progress','waiting_player','escalated',
      'resolved','closed','rejected')),
  subject TEXT NOT NULL,
  description TEXT NOT NULL,
  related_security_event_id BIGINT REFERENCES rc2.security_audit_events(id) ON DELETE SET NULL,
  related_observability_incident_id BIGINT REFERENCES rc2.observability_incidents(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at TIMESTAMPTZ
);

CREATE INDEX idx_admin_support_cases_queue
  ON rc2.admin_support_cases(case_status, case_priority, created_at DESC);
CREATE INDEX idx_admin_support_cases_player
  ON rc2.admin_support_cases(player_id, created_at DESC);

CREATE TABLE rc2.admin_moderation_cases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  case_key TEXT NOT NULL UNIQUE,
  reported_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  target_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  assigned_moderator_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  report_category TEXT NOT NULL
    CHECK (report_category IN ('harassment','spam','cheating','exploiting','impersonation',
      'fraud','inappropriate_content','other')),
  moderation_status TEXT NOT NULL DEFAULT 'reported'
    CHECK (moderation_status IN ('reported','triaged','investigating','action_pending',
      'actioned','dismissed','appealed','closed')),
  severity TEXT NOT NULL DEFAULT 'normal'
    CHECK (severity IN ('low','normal','high','critical')),
  report_summary TEXT NOT NULL,
  evidence_references JSONB NOT NULL DEFAULT '[]'::jsonb,
  opened_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  closed_at TIMESTAMPTZ,
  resolution_summary TEXT
);

CREATE INDEX idx_admin_moderation_queue
  ON rc2.admin_moderation_cases(moderation_status, severity, opened_at DESC);

CREATE TABLE rc2.admin_content_change_sets (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  change_set_key TEXT NOT NULL UNIQUE,
  content_area TEXT NOT NULL
    CHECK (content_area IN ('recipe','ingredient','item','event','promotion','localization','ui','asset','other')),
  target_game_version_id BIGINT REFERENCES rc2.game_versions(id) ON DELETE RESTRICT,
  change_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (change_status IN ('draft','in_review','approved','rejected','scheduled','published','rolled_back','cancelled')),
  change_summary TEXT NOT NULL,
  proposed_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  reviewed_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  approved_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  reviewed_at TIMESTAMPTZ,
  approved_at TIMESTAMPTZ,
  published_at TIMESTAMPTZ,
  rollback_of_change_set_id BIGINT REFERENCES rc2.admin_content_change_sets(id) ON DELETE SET NULL,
  CHECK (reviewed_at IS NULL OR reviewed_at >= created_at),
  CHECK (approved_at IS NULL OR (reviewed_at IS NOT NULL AND approved_at >= reviewed_at)),
  CHECK (published_at IS NULL OR (approved_at IS NOT NULL AND published_at >= approved_at))
);

CREATE TABLE rc2.admin_content_change_entries (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  change_set_id BIGINT NOT NULL REFERENCES rc2.admin_content_change_sets(id) ON DELETE CASCADE,
  entity_type TEXT NOT NULL
    CHECK (entity_type IN ('recipe','ingredient','item','event','promotion','locale_string','ui_definition','asset_metadata','other')),
  entity_key TEXT NOT NULL,
  operation_type TEXT NOT NULL
    CHECK (operation_type IN ('create','update','deprecate','restore','link','unlink')),
  before_snapshot JSONB,
  proposed_snapshot JSONB NOT NULL,
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id) ON DELETE SET NULL,
  entry_notes TEXT,
  UNIQUE(change_set_id, entity_type, entity_key, operation_type)
);

CREATE TABLE rc2.admin_economy_adjustment_requests (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  request_key TEXT NOT NULL UNIQUE,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  wallet_id BIGINT REFERENCES rc2.wallets(id) ON DELETE RESTRICT,
  currency_code TEXT,
  requested_amount NUMERIC(18,2) NOT NULL CHECK (requested_amount <> 0),
  adjustment_reason TEXT NOT NULL,
  request_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (request_status IN ('pending','approved','rejected','applied','cancelled','reversed')),
  requested_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  reviewed_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  applied_wallet_transaction_id BIGINT REFERENCES rc2.wallet_transactions(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  reviewed_at TIMESTAMPTZ,
  applied_at TIMESTAMPTZ,
  CHECK (reviewed_at IS NULL OR reviewed_at >= created_at),
  CHECK (applied_at IS NULL OR (reviewed_at IS NOT NULL AND applied_at >= reviewed_at))
);

CREATE TABLE rc2.admin_action_records (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  workspace_id BIGINT REFERENCES rc2.admin_workspaces(id) ON DELETE SET NULL,
  actor_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  action_key TEXT NOT NULL,
  target_type TEXT NOT NULL,
  target_reference TEXT,
  action_status TEXT NOT NULL
    CHECK (action_status IN ('requested','approved','executed','rejected','failed','rolled_back')),
  permission_key TEXT NOT NULL,
  request_id TEXT,
  before_snapshot JSONB,
  after_snapshot JSONB,
  reason TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  approved_by_player_id BIGINT REFERENCES rc2.players(id) ON DELETE SET NULL,
  approved_at TIMESTAMPTZ,
  executed_at TIMESTAMPTZ,
  security_audit_event_id BIGINT REFERENCES rc2.security_audit_events(id) ON DELETE SET NULL,
  CHECK (approved_at IS NULL OR approved_at >= created_at),
  CHECK (executed_at IS NULL OR executed_at >= created_at)
);

CREATE INDEX idx_admin_action_actor_time
  ON rc2.admin_action_records(actor_player_id, created_at DESC);
CREATE INDEX idx_admin_action_target
  ON rc2.admin_action_records(target_type, target_reference, created_at DESC);

CREATE TABLE rc2.admin_dashboard_metric_bindings (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  workspace_id BIGINT NOT NULL REFERENCES rc2.admin_workspaces(id) ON DELETE CASCADE,
  metric_definition_id BIGINT NOT NULL REFERENCES rc2.observability_metric_definitions(id) ON DELETE RESTRICT,
  display_order INTEGER NOT NULL DEFAULT 0,
  visualization_key TEXT NOT NULL
    CHECK (visualization_key IN ('number','line','bar','table','status','other')),
  display_config JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(workspace_id, metric_definition_id)
);

-- Administrative control requirements:
-- 1. Admin access reuses security_roles/permissions/player_role_assignments; deny by default.
-- 2. Every read of sensitive player/account data and every mutation must be authorized and audited.
-- 3. Support/moderation views must minimize exposed personal data and enforce case-based access.
-- 4. Content changes require evidence/version compatibility, review and approval before publication.
-- 5. High-impact actions require separation of duties: requester and approver must differ.
-- 6. Economy adjustments must never update wallet balances directly; apply through approved,
--    idempotent wallet_transactions in the same transaction as the adjustment status.
-- 7. Moderation decisions link to evidence and security workflows; reports are not proof.
-- 8. Admin action records are append-only operational audit evidence; corrections are new records.
-- 9. Dashboard metrics reuse observability definitions; do not create duplicate metric stores.
-- 10. Do not expose internal admin routes or rely on obscurity as an access-control mechanism.
-- 11. This schema is a design artifact. Validate migration order, constraints and permissions in PostgreSQL.
