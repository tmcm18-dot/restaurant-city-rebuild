-- Restaurant City Rebuild
-- Phase 2 / Block 4: economy, progression, unlock rules and rewards.
-- Reconstruction model. Exact historical values must be versioned and evidence-backed.
-- Depends on rc2 content, player/restaurant state and mechanics schemas.

CREATE TABLE rc2.currency_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  currency_code TEXT NOT NULL,
  display_name TEXT NOT NULL,
  currency_class TEXT NOT NULL
    CHECK (currency_class IN ('soft','premium','event','loyalty','other')),
  can_be_purchased BOOLEAN NOT NULL DEFAULT false,
  can_be_earned BOOLEAN NOT NULL DEFAULT true,
  display_order SMALLINT NOT NULL DEFAULT 0,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_notes TEXT,
  UNIQUE(game_version_id, currency_code)
);

CREATE TABLE rc2.economy_parameters (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  parameter_key TEXT NOT NULL,
  parameter_value JSONB NOT NULL,
  unit TEXT,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  valid_from TIMESTAMPTZ,
  valid_until TIMESTAMPTZ,
  notes TEXT,
  UNIQUE(game_version_id, parameter_key, valid_from),
  CHECK (valid_until IS NULL OR valid_from IS NULL OR valid_until > valid_from)
);

CREATE TABLE rc2.level_requirements (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  progression_track TEXT NOT NULL
    CHECK (progression_track IN ('player','restaurant','employee','other')),
  target_level INTEGER NOT NULL CHECK (target_level >= 1),
  total_experience_required BIGINT NOT NULL CHECK (total_experience_required >= 0),
  unlock_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, progression_track, target_level)
);

CREATE TABLE rc2.progression_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  progression_track TEXT NOT NULL
    CHECK (progression_track IN ('player','restaurant','employee','recipe','other')),
  event_key TEXT NOT NULL,
  experience_delta BIGINT NOT NULL DEFAULT 0,
  points_delta BIGINT NOT NULL DEFAULT 0,
  source_type TEXT NOT NULL,
  source_key TEXT,
  idempotency_key TEXT NOT NULL UNIQUE,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  event_data JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_progression_events_player_time
  ON rc2.progression_events(player_id, occurred_at DESC);

CREATE TABLE rc2.unlock_rules (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  rule_key TEXT NOT NULL,
  unlock_type TEXT NOT NULL
    CHECK (unlock_type IN ('recipe','item','ingredient','employee','floor','feature','event','other')),
  target_key TEXT NOT NULL,
  conditions JSONB NOT NULL DEFAULT '{}'::jsonb,
  rule_priority INTEGER NOT NULL DEFAULT 0,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, rule_key)
);

CREATE TABLE rc2.reward_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  reward_key TEXT NOT NULL,
  reward_type TEXT NOT NULL
    CHECK (reward_type IN ('currency','experience','ingredient','item','recipe','points','other')),
  target_key TEXT,
  quantity NUMERIC(18,3) NOT NULL CHECK (quantity > 0),
  currency_code TEXT,
  reward_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, reward_key),
  CHECK ((reward_type = 'currency' AND currency_code IS NOT NULL) OR reward_type <> 'currency')
);

CREATE TABLE rc2.reward_grants (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  reward_definition_id BIGINT NOT NULL REFERENCES rc2.reward_definitions(id),
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  grant_source_type TEXT NOT NULL,
  grant_source_key TEXT,
  granted_quantity NUMERIC(18,3) NOT NULL CHECK (granted_quantity > 0),
  granted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE,
  grant_status TEXT NOT NULL DEFAULT 'applied'
    CHECK (grant_status IN ('pending','applied','rejected','reversed')),
  grant_payload JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_reward_grants_player_time
  ON rc2.reward_grants(player_id, granted_at DESC);

CREATE TABLE rc2.shop_offers (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  offer_key TEXT NOT NULL,
  offer_type TEXT NOT NULL
    CHECK (offer_type IN ('item','ingredient','recipe','bundle','expansion','other')),
  item_version_id BIGINT REFERENCES rc2.item_versions(id),
  recipe_version_id BIGINT REFERENCES rc2.recipe_versions(id),
  ingredient_version_id BIGINT REFERENCES rc2.ingredient_versions(id),
  quantity NUMERIC(14,3) NOT NULL DEFAULT 1 CHECK (quantity > 0),
  currency_code TEXT NOT NULL,
  price NUMERIC(18,2) NOT NULL CHECK (price >= 0),
  required_level INTEGER CHECK (required_level IS NULL OR required_level >= 1),
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  offer_status TEXT NOT NULL DEFAULT 'draft'
    CHECK (offer_status IN ('draft','active','paused','expired','withdrawn')),
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, offer_key),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at),
  CHECK (
    (offer_type = 'item' AND item_version_id IS NOT NULL) OR
    (offer_type = 'recipe' AND recipe_version_id IS NOT NULL) OR
    (offer_type = 'ingredient' AND ingredient_version_id IS NOT NULL) OR
    (offer_type IN ('bundle','expansion','other'))
  )
);

CREATE TABLE rc2.shop_purchases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  offer_id BIGINT NOT NULL REFERENCES rc2.shop_offers(id),
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  restaurant_id BIGINT REFERENCES rc2.restaurants(id) ON DELETE SET NULL,
  quantity NUMERIC(14,3) NOT NULL CHECK (quantity > 0),
  currency_code TEXT NOT NULL,
  unit_price NUMERIC(18,2) NOT NULL CHECK (unit_price >= 0),
  total_price NUMERIC(18,2) NOT NULL CHECK (total_price >= 0),
  wallet_transaction_id BIGINT REFERENCES rc2.wallet_transactions(id),
  purchased_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE,
  purchase_status TEXT NOT NULL DEFAULT 'completed'
    CHECK (purchase_status IN ('pending','completed','cancelled','refunded','failed')),
  purchase_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_shop_purchases_player_time
  ON rc2.shop_purchases(player_id, purchased_at DESC);

CREATE TABLE rc2.restaurant_financial_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  session_id BIGINT REFERENCES rc2.restaurant_sessions(id) ON DELETE SET NULL,
  event_type TEXT NOT NULL
    CHECK (event_type IN ('sale','ingredient_cost','purchase','salary','reward','tip','refund','adjustment','other')),
  currency_code TEXT NOT NULL,
  amount NUMERIC(18,2) NOT NULL CHECK (amount >= 0),
  direction TEXT NOT NULL CHECK (direction IN ('income','expense')),
  source_type TEXT,
  source_key TEXT,
  wallet_transaction_id BIGINT REFERENCES rc2.wallet_transactions(id),
  idempotency_key TEXT NOT NULL UNIQUE,
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  event_data JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE INDEX idx_restaurant_financial_events_time
  ON rc2.restaurant_financial_events(restaurant_id, occurred_at DESC);

CREATE TABLE rc2.recipe_upgrade_attempts (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  recipe_version_id BIGINT NOT NULL REFERENCES rc2.recipe_versions(id),
  from_level SMALLINT NOT NULL CHECK (from_level BETWEEN 0 AND 9),
  target_level SMALLINT NOT NULL CHECK (target_level BETWEEN 1 AND 10),
  attempt_status TEXT NOT NULL
    CHECK (attempt_status IN ('pending','succeeded','rejected','cancelled')),
  idempotency_key TEXT NOT NULL UNIQUE,
  attempted_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  result_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (target_level = from_level + 1),
  CHECK (completed_at IS NULL OR completed_at >= attempted_at)
);

CREATE TABLE rc2.recipe_upgrade_attempt_costs (
  attempt_id BIGINT NOT NULL REFERENCES rc2.recipe_upgrade_attempts(id) ON DELETE CASCADE,
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id),
  required_quantity NUMERIC(14,3) NOT NULL CHECK (required_quantity > 0),
  consumed_quantity NUMERIC(14,3) NOT NULL DEFAULT 0 CHECK (consumed_quantity >= 0),
  PRIMARY KEY(attempt_id, ingredient_version_id),
  CHECK (consumed_quantity <= required_quantity)
);

-- Implementation constraints:
-- 1. Currency code must be checked against currency_definitions for the active game version.
-- 2. Wallet balance changes and wallet_transactions insertion must be atomic.
-- 3. Reward grants, purchases and progression events must be idempotent.
-- 4. Level-ups and unlocks must be evaluated from version-scoped rules.
-- 5. A recipe upgrade must consume the exact version-scoped requirements in one transaction.
-- 6. Financial event direction and wallet transaction semantics must be reconciled by service logic.
-- 7. Do not seed historical prices, XP thresholds or reward quantities without evidence.
