-- Restaurant City Rebuild
-- Phase 2 / Block 6: timed events, promotions and special content activities.
-- Design layer over rc2.events/event_versions, recipe/item availability and rewards.
-- Historical presence, dates, quantities and eligibility must be evidence-backed.

CREATE TABLE rc2.event_participations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event_version_id BIGINT NOT NULL REFERENCES rc2.event_versions(id) ON DELETE CASCADE,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  participation_status TEXT NOT NULL DEFAULT 'active'
    CHECK (participation_status IN ('active','completed','abandoned','disqualified')),
  joined_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  participant_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(event_version_id, player_id),
  CHECK (completed_at IS NULL OR completed_at >= joined_at)
);

CREATE TABLE rc2.event_objectives (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event_version_id BIGINT NOT NULL REFERENCES rc2.event_versions(id) ON DELETE CASCADE,
  objective_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  objective_type TEXT NOT NULL
    CHECK (objective_type IN ('collect','cook','serve','visit','purchase','upgrade','social','score','other')),
  target_value NUMERIC(18,3) CHECK (target_value IS NULL OR target_value > 0),
  objective_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  sequence_order INTEGER NOT NULL DEFAULT 0,
  is_required BOOLEAN NOT NULL DEFAULT true,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(event_version_id, objective_key)
);

CREATE TABLE rc2.player_event_objective_progress (
  participation_id BIGINT NOT NULL REFERENCES rc2.event_participations(id) ON DELETE CASCADE,
  objective_id BIGINT NOT NULL REFERENCES rc2.event_objectives(id) ON DELETE CASCADE,
  progress_value NUMERIC(18,3) NOT NULL DEFAULT 0 CHECK (progress_value >= 0),
  objective_status TEXT NOT NULL DEFAULT 'in_progress'
    CHECK (objective_status IN ('locked','in_progress','completed','claimed')),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  progress_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  PRIMARY KEY(participation_id, objective_id),
  CHECK (completed_at IS NULL OR completed_at <= updated_at)
);

CREATE TABLE rc2.event_reward_tiers (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event_version_id BIGINT NOT NULL REFERENCES rc2.event_versions(id) ON DELETE CASCADE,
  tier_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  required_progress JSONB NOT NULL DEFAULT '{}'::jsonb,
  reward_definition_id BIGINT NOT NULL REFERENCES rc2.reward_definitions(id),
  tier_order INTEGER NOT NULL DEFAULT 0,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(event_version_id, tier_key)
);

CREATE TABLE rc2.event_reward_claims (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  participation_id BIGINT NOT NULL REFERENCES rc2.event_participations(id) ON DELETE CASCADE,
  reward_tier_id BIGINT NOT NULL REFERENCES rc2.event_reward_tiers(id),
  reward_grant_id BIGINT REFERENCES rc2.reward_grants(id),
  claim_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (claim_status IN ('pending','claimed','rejected','reversed')),
  claimed_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(participation_id, reward_tier_id),
  CHECK (claimed_at IS NULL OR claimed_at >= now() - interval '100 years')
);

CREATE TABLE rc2.promotion_campaigns (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  campaign_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  description TEXT,
  campaign_type TEXT NOT NULL
    CHECK (campaign_type IN ('discount','bundle','freebie','featured_content','coupon','other')),
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  eligibility_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  campaign_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (campaign_status IN ('draft','scheduled','active','paused','expired','withdrawn')),
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, campaign_key),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at)
);

CREATE TABLE rc2.promotion_offer_links (
  promotion_campaign_id BIGINT NOT NULL REFERENCES rc2.promotion_campaigns(id) ON DELETE CASCADE,
  shop_offer_id BIGINT NOT NULL REFERENCES rc2.shop_offers(id),
  display_order INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY(promotion_campaign_id, shop_offer_id)
);

CREATE TABLE rc2.promotion_reward_links (
  promotion_campaign_id BIGINT NOT NULL REFERENCES rc2.promotion_campaigns(id) ON DELETE CASCADE,
  reward_definition_id BIGINT NOT NULL REFERENCES rc2.reward_definitions(id),
  PRIMARY KEY(promotion_campaign_id, reward_definition_id)
);

CREATE TABLE rc2.promotion_redemptions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  promotion_campaign_id BIGINT NOT NULL REFERENCES rc2.promotion_campaigns(id),
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  redemption_code TEXT,
  redemption_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (redemption_status IN ('pending','redeemed','rejected','expired','reversed')),
  redeemed_at TIMESTAMPTZ,
  reward_grant_id BIGINT REFERENCES rc2.reward_grants(id),
  idempotency_key TEXT NOT NULL UNIQUE,
  redemption_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_promotion_redemptions_player
  ON rc2.promotion_redemptions(player_id, redeemed_at DESC);

-- Special modes/features (e.g. Gourmet King, Fan Freebies, Smoothie Station)
-- are data-driven; this table does not assert that a mode existed in every build.
CREATE TABLE rc2.special_activity_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  activity_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  activity_type TEXT NOT NULL
    CHECK (activity_type IN ('challenge','freebie','recipe_station','bonus_program','other')),
  description TEXT,
  availability_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  activity_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (activity_status IN ('enabled','disabled','provisional','retired')),
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, activity_key),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at)
);

CREATE TABLE rc2.special_activity_steps (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  activity_definition_id BIGINT NOT NULL REFERENCES rc2.special_activity_definitions(id) ON DELETE CASCADE,
  step_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  step_type TEXT NOT NULL
    CHECK (step_type IN ('task','recipe_unlock','free_claim','score_threshold','milestone','other')),
  step_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  recipe_version_id BIGINT REFERENCES rc2.recipe_versions(id),
  reward_definition_id BIGINT REFERENCES rc2.reward_definitions(id),
  sequence_order INTEGER NOT NULL DEFAULT 0,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(activity_definition_id, step_key)
);

CREATE TABLE rc2.player_special_activity_progress (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  activity_definition_id BIGINT NOT NULL REFERENCES rc2.special_activity_definitions(id),
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  step_id BIGINT REFERENCES rc2.special_activity_steps(id),
  progress_status TEXT NOT NULL DEFAULT 'in_progress'
    CHECK (progress_status IN ('in_progress','completed','claimed','expired','rejected')),
  progress_value NUMERIC(18,3) NOT NULL DEFAULT 0 CHECK (progress_value >= 0),
  progress_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  reward_grant_id BIGINT REFERENCES rc2.reward_grants(id),
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (completed_at IS NULL OR completed_at >= started_at)
);

CREATE INDEX idx_special_activity_progress_player
  ON rc2.player_special_activity_progress(player_id, activity_definition_id);

-- Integrity requirements enforced by services/transactions:
-- 1. Event participation is allowed only within the event window and eligibility rules.
-- 2. Objective progress is derived from authoritative game events, not client totals.
-- 3. Reward claims and grants must be atomic/idempotent and version-compatible.
-- 4. Promotion dates, eligibility, coupon reuse and redemption limits need transactional checks.
-- 5. Special activity steps may reference recipes/rewards only from compatible game versions.
-- 6. Recipe availability remains in recipe_versions/event_recipe_availability; do not duplicate it here.
-- 7. Event item rewards remain in event_item_rewards; this block models player progress and claims.
