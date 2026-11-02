-- Restaurant City Rebuild
-- Phase 2: versioned content and evidence model (design draft)
-- This is a new reconstruction schema, not the original Playfish database.
-- Apply only after review; it is intentionally isolated in schema rc2.

CREATE SCHEMA IF NOT EXISTS rc2;

CREATE TABLE rc2.game_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  version_code TEXT NOT NULL UNIQUE,
  display_label TEXT,
  platform TEXT NOT NULL DEFAULT 'facebook_web',
  build_channel TEXT,
  released_at DATE,
  retired_at DATE,
  evidence_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (evidence_status IN ('confirmed','corroborated','provisional','pending','unavailable')),
  notes TEXT,
  CHECK (retired_at IS NULL OR released_at IS NULL OR retired_at >= released_at)
);

CREATE TABLE rc2.sources (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  title TEXT NOT NULL,
  url TEXT,
  publisher TEXT,
  source_type TEXT NOT NULL
    CHECK (source_type IN ('primary','client_code','official_announcement','community_archive','wiki','guide','forum','screenshot','binary_asset','other')),
  published_at DATE,
  accessed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  reliability TEXT NOT NULL DEFAULT 'secondary'
    CHECK (reliability IN ('primary','strong_secondary','secondary','community_unverified','unknown')),
  notes TEXT
);

CREATE TABLE rc2.evidence_records (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  source_id BIGINT NOT NULL REFERENCES rc2.sources(id),
  game_version_id BIGINT REFERENCES rc2.game_versions(id),
  locator TEXT,
  evidence_kind TEXT NOT NULL
    CHECK (evidence_kind IN ('text','screenshot','source_code','binary','video','community_report','measurement','other')),
  claim TEXT NOT NULL,
  confidence TEXT NOT NULL DEFAULT 'provisional'
    CHECK (confidence IN ('confirmed','corroborated','provisional','disputed','rejected')),
  observed_at TIMESTAMPTZ,
  notes TEXT
);

-- Canonical identity is separated from version-specific presentation and rules.
CREATE TABLE rc2.ingredients (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  canonical_key TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.ingredient_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ingredient_id BIGINT NOT NULL REFERENCES rc2.ingredients(id),
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  display_name TEXT NOT NULL,
  ingredient_group TEXT,
  rarity TEXT,
  is_tradeable BOOLEAN,
  attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  UNIQUE (ingredient_id, game_version_id)
);

CREATE TABLE rc2.recipes (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  canonical_key TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.recipe_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  recipe_id BIGINT NOT NULL REFERENCES rc2.recipes(id),
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  display_name TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('starter','main','dessert','drink','smoothie','special','unknown')),
  unlock_level INTEGER CHECK (unlock_level IS NULL OR unlock_level >= 0),
  base_cost NUMERIC(12,2) CHECK (base_cost IS NULL OR base_cost >= 0),
  availability_type TEXT NOT NULL DEFAULT 'unknown'
    CHECK (availability_type IN ('standard','event','promotion','fan_freebie','gourmet_king','smoothie_station','limited_offer','unknown')),
  valid_from TIMESTAMPTZ,
  valid_until TIMESTAMPTZ,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  notes TEXT,
  UNIQUE (recipe_id, game_version_id),
  CHECK (valid_until IS NULL OR valid_from IS NULL OR valid_until > valid_from)
);

-- Ingredients consumed to learn/prepare the recipe. Repeated ingredients are quantities.
CREATE TABLE rc2.recipe_ingredients (
  recipe_version_id BIGINT NOT NULL REFERENCES rc2.recipe_versions(id) ON DELETE CASCADE,
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id),
  quantity NUMERIC(12,3) NOT NULL CHECK (quantity > 0),
  requirement_type TEXT NOT NULL DEFAULT 'learn'
    CHECK (requirement_type IN ('learn','prepare','serve','other')),
  PRIMARY KEY (recipe_version_id, ingredient_version_id, requirement_type)
);

-- Upgrade costs are kept separate from the base recipe ingredient list.
CREATE TABLE rc2.recipe_upgrade_requirements (
  recipe_version_id BIGINT NOT NULL REFERENCES rc2.recipe_versions(id) ON DELETE CASCADE,
  target_level SMALLINT NOT NULL CHECK (target_level BETWEEN 1 AND 10),
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id),
  quantity NUMERIC(12,3) NOT NULL CHECK (quantity > 0),
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  PRIMARY KEY (recipe_version_id, target_level, ingredient_version_id)
);

CREATE TABLE rc2.items (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  canonical_key TEXT NOT NULL UNIQUE,
  item_family TEXT NOT NULL
    CHECK (item_family IN ('furniture','decoration','appliance','building','avatar','clothing','employee','expansion','other'))
);

CREATE TABLE rc2.item_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  item_id BIGINT NOT NULL REFERENCES rc2.items(id),
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  display_name TEXT NOT NULL,
  category TEXT,
  price_coins NUMERIC(12,2),
  price_premium NUMERIC(12,2),
  unlock_level INTEGER,
  footprint_x SMALLINT,
  footprint_y SMALLINT,
  rotation_supported BOOLEAN,
  attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  UNIQUE (item_id, game_version_id)
);

CREATE TABLE rc2.events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  canonical_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL
);

CREATE TABLE rc2.event_versions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  event_id BIGINT NOT NULL REFERENCES rc2.events(id),
  game_version_id BIGINT REFERENCES rc2.game_versions(id),
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  description TEXT,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at)
);

CREATE TABLE rc2.event_recipe_availability (
  event_version_id BIGINT NOT NULL REFERENCES rc2.event_versions(id) ON DELETE CASCADE,
  recipe_version_id BIGINT NOT NULL REFERENCES rc2.recipe_versions(id),
  availability_note TEXT,
  PRIMARY KEY (event_version_id, recipe_version_id)
);

CREATE TABLE rc2.event_item_rewards (
  event_version_id BIGINT NOT NULL REFERENCES rc2.event_versions(id) ON DELETE CASCADE,
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id),
  quantity NUMERIC(12,3) NOT NULL DEFAULT 1 CHECK (quantity > 0),
  PRIMARY KEY (event_version_id, item_version_id)
);

CREATE TABLE rc2.assets (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  filename TEXT NOT NULL,
  asset_type TEXT NOT NULL,
  game_version_id BIGINT REFERENCES rc2.game_versions(id),
  sha256 CHAR(64),
  file_size_bytes BIGINT CHECK (file_size_bytes IS NULL OR file_size_bytes >= 0),
  origin TEXT,
  rights_status TEXT NOT NULL DEFAULT 'unknown'
    CHECK (rights_status IN ('owned','licensed','permission_pending','restricted','unknown')),
  recovery_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (recovery_status IN ('verified','partial','pending','unavailable','excluded')),
  notes TEXT
);

-- Explicit many-to-many links avoid an unvalidated polymorphic record_id.
CREATE TABLE rc2.evidence_links (
  evidence_record_id BIGINT NOT NULL REFERENCES rc2.evidence_records(id) ON DELETE CASCADE,
  entity_type TEXT NOT NULL
    CHECK (entity_type IN ('game_version','ingredient','ingredient_version','recipe','recipe_version','item','item_version','event','event_version','asset')),
  entity_id BIGINT NOT NULL,
  relation TEXT NOT NULL DEFAULT 'supports'
    CHECK (relation IN ('supports','contradicts','mentions','derived_from')),
  PRIMARY KEY (evidence_record_id, entity_type, entity_id, relation)
);

CREATE INDEX idx_evidence_version ON rc2.evidence_records(game_version_id);
CREATE INDEX idx_recipe_versions_game ON rc2.recipe_versions(game_version_id);
CREATE INDEX idx_ingredient_versions_game ON rc2.ingredient_versions(game_version_id);
CREATE INDEX idx_item_versions_game ON rc2.item_versions(game_version_id);
CREATE INDEX idx_event_versions_window ON rc2.event_versions(starts_at, ends_at);
CREATE INDEX idx_evidence_links_entity ON rc2.evidence_links(entity_type, entity_id);

-- NOTE: evidence_links.entity_id is polymorphic by design; ingestion/validation
-- tooling must enforce that the referenced row exists for the selected entity_type.
