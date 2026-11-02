-- Restaurant City Rebuild
-- Phase 2 / Block 5: social graph, restaurant visits, gifts, achievements and notifications.
-- Reconstruction model; historical features and rules must be verified per game version.
-- Depends on rc2 player, restaurant, inventory, reward and evidence schemas.

CREATE TABLE rc2.social_feature_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  feature_key TEXT NOT NULL,
  enabled BOOLEAN NOT NULL DEFAULT true,
  configuration JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, feature_key)
);

-- player_relationships from block 2 stores directed relationship records.
-- This table stores invitations and their lifecycle; accepted relationships are
-- materialized into player_relationships by an application transaction.
CREATE TABLE rc2.social_invitations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  sender_player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  recipient_player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  invitation_type TEXT NOT NULL
    CHECK (invitation_type IN ('friend','neighbor','other')),
  invitation_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (invitation_status IN ('pending','accepted','declined','cancelled','expired')),
  message TEXT,
  sent_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  responded_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (sender_player_id <> recipient_player_id),
  CHECK (responded_at IS NULL OR responded_at >= sent_at),
  CHECK (expires_at IS NULL OR expires_at > sent_at)
);

CREATE INDEX idx_social_invitations_recipient
  ON rc2.social_invitations(recipient_player_id, invitation_status, sent_at DESC);

CREATE TABLE rc2.restaurant_visits (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  visitor_player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  host_player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  visit_status TEXT NOT NULL DEFAULT 'started'
    CHECK (visit_status IN ('started','completed','abandoned','blocked','failed')),
  visit_mode TEXT NOT NULL DEFAULT 'social'
    CHECK (visit_mode IN ('social','public','event','test')),
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  ended_at TIMESTAMPTZ,
  visit_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (visitor_player_id <> host_player_id),
  CHECK (ended_at IS NULL OR ended_at >= started_at)
);

CREATE INDEX idx_restaurant_visits_host_time
  ON rc2.restaurant_visits(host_player_id, started_at DESC);
CREATE INDEX idx_restaurant_visits_visitor_time
  ON rc2.restaurant_visits(visitor_player_id, started_at DESC);

CREATE TABLE rc2.social_interactions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  visit_id BIGINT REFERENCES rc2.restaurant_visits(id) ON DELETE SET NULL,
  actor_player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  target_player_id BIGINT REFERENCES rc2.players(id) ON DELETE CASCADE,
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE SET NULL,
  interaction_type TEXT NOT NULL,
  interaction_status TEXT NOT NULL DEFAULT 'completed'
    CHECK (interaction_status IN ('pending','completed','rejected','cancelled')),
  interaction_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (target_player_id IS NULL OR target_player_id <> actor_player_id)
);

CREATE INDEX idx_social_interactions_actor_time
  ON rc2.social_interactions(actor_player_id, occurred_at DESC);

CREATE TABLE rc2.social_gift_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  gift_key TEXT NOT NULL,
  gift_type TEXT NOT NULL
    CHECK (gift_type IN ('item','ingredient','currency','reward','message','other')),
  reward_definition_id BIGINT REFERENCES rc2.reward_definitions(id),
  gift_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  daily_limit INTEGER CHECK (daily_limit IS NULL OR daily_limit >= 0),
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, gift_key)
);

CREATE TABLE rc2.social_gifts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  gift_definition_id BIGINT REFERENCES rc2.social_gift_definitions(id),
  sender_player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  recipient_player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  gift_status TEXT NOT NULL DEFAULT 'sent'
    CHECK (gift_status IN ('sent','claimed','declined','expired','revoked')),
  gift_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  sent_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  claimed_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (sender_player_id <> recipient_player_id),
  CHECK (claimed_at IS NULL OR claimed_at >= sent_at)
);

CREATE INDEX idx_social_gifts_recipient
  ON rc2.social_gifts(recipient_player_id, gift_status, sent_at DESC);

CREATE TABLE rc2.achievement_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  achievement_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  criteria JSONB NOT NULL DEFAULT '{}'::jsonb,
  reward_definition_id BIGINT REFERENCES rc2.reward_definitions(id),
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, achievement_key)
);

CREATE TABLE rc2.player_achievements (
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  achievement_definition_id BIGINT NOT NULL REFERENCES rc2.achievement_definitions(id),
  achievement_status TEXT NOT NULL DEFAULT 'in_progress'
    CHECK (achievement_status IN ('in_progress','completed','claimed')),
  progress JSONB NOT NULL DEFAULT '{}'::jsonb,
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  claimed_at TIMESTAMPTZ,
  PRIMARY KEY(player_id, achievement_definition_id),
  CHECK (completed_at IS NULL OR completed_at >= started_at),
  CHECK (claimed_at IS NULL OR (completed_at IS NOT NULL AND claimed_at >= completed_at))
);

CREATE TABLE rc2.leaderboard_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  leaderboard_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  metric_key TEXT NOT NULL,
  scope_type TEXT NOT NULL
    CHECK (scope_type IN ('global','friends','regional','event','other')),
  period_type TEXT NOT NULL
    CHECK (period_type IN ('all_time','daily','weekly','monthly','event','custom')),
  ranking_direction TEXT NOT NULL DEFAULT 'desc'
    CHECK (ranking_direction IN ('asc','desc')),
  configuration JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, leaderboard_key)
);

CREATE TABLE rc2.leaderboard_entries (
  leaderboard_id BIGINT NOT NULL REFERENCES rc2.leaderboard_definitions(id) ON DELETE CASCADE,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  score NUMERIC(20,4) NOT NULL,
  rank_position INTEGER CHECK (rank_position IS NULL OR rank_position >= 1),
  period_start TIMESTAMPTZ,
  period_end TIMESTAMPTZ,
  calculated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  entry_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(leaderboard_id, player_id, calculated_at),
  CHECK (period_end IS NULL OR period_start IS NULL OR period_end > period_start)
);

CREATE INDEX idx_leaderboard_entries_rank
  ON rc2.leaderboard_entries(leaderboard_id, rank_position);

CREATE TABLE rc2.player_notifications (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  notification_type TEXT NOT NULL,
  title TEXT NOT NULL,
  body TEXT,
  notification_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  read_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (read_at IS NULL OR read_at >= created_at),
  CHECK (expires_at IS NULL OR expires_at > created_at)
);

CREATE INDEX idx_player_notifications_unread
  ON rc2.player_notifications(player_id, created_at DESC)
  WHERE read_at IS NULL;

CREATE TABLE rc2.player_activity_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  activity_type TEXT NOT NULL,
  visibility TEXT NOT NULL DEFAULT 'friends'
    CHECK (visibility IN ('private','friends','public')),
  activity_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  expires_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (expires_at IS NULL OR expires_at > occurred_at)
);

CREATE INDEX idx_player_activity_feed
  ON rc2.player_activity_events(player_id, occurred_at DESC);

-- Integrity and privacy rules enforced by application services:
-- 1. Check blocks and privacy settings before invitations, visits, gifts or feed reads.
-- 2. A visit's host_player_id must own the referenced restaurant.
-- 3. A gift claim must apply its reward exactly once, atomically with status change.
-- 4. Daily gift limits require a transaction/locking strategy; a simple CHECK is insufficient.
-- 5. Leaderboard scores/ranks are derived server-side, never accepted from clients.
-- 6. Notification and activity generation must be idempotent and respect visibility.
-- 7. Social rewards, visit bonuses and achievement rewards must reference versioned definitions.
