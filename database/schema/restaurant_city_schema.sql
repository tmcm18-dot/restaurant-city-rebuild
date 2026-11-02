-- Restaurant City Rebuild: research-first PostgreSQL schema
-- This is a proposed schema, not a recovered original database.

CREATE TABLE game_versions (
  id BIGSERIAL PRIMARY KEY,
  version_code TEXT NOT NULL UNIQUE,
  label TEXT,
  released_at DATE,
  retired_at DATE,
  evidence_status TEXT NOT NULL DEFAULT 'provisional',
  notes TEXT
);

CREATE TABLE sources (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  url TEXT,
  publisher TEXT,
  published_at DATE,
  accessed_at DATE NOT NULL DEFAULT CURRENT_DATE,
  source_type TEXT NOT NULL,
  reliability TEXT NOT NULL DEFAULT 'secondary',
  notes TEXT
);

CREATE TABLE assets (
  id BIGSERIAL PRIMARY KEY,
  filename TEXT NOT NULL,
  asset_type TEXT NOT NULL,
  version_id BIGINT REFERENCES game_versions(id),
  sha256 CHAR(64),
  file_size_bytes BIGINT,
  origin TEXT,
  rights_status TEXT NOT NULL DEFAULT 'unknown',
  recovery_status TEXT NOT NULL DEFAULT 'pending',
  notes TEXT
);

CREATE TABLE items (
  id BIGSERIAL PRIMARY KEY,
  canonical_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  category TEXT,
  description TEXT
);

CREATE TABLE item_version_data (
  id BIGSERIAL PRIMARY KEY,
  item_id BIGINT NOT NULL REFERENCES items(id) ON DELETE CASCADE,
  version_id BIGINT NOT NULL REFERENCES game_versions(id),
  price NUMERIC(12,2),
  unlock_level INTEGER,
  attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(item_id, version_id)
);

CREATE TABLE ingredients (
  id BIGSERIAL PRIMARY KEY,
  canonical_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  category TEXT
);

CREATE TABLE recipes (
  id BIGSERIAL PRIMARY KEY,
  canonical_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  version_id BIGINT REFERENCES game_versions(id),
  unlock_level INTEGER,
  upgrade_level INTEGER,
  evidence_status TEXT NOT NULL DEFAULT 'provisional',
  notes TEXT
);

CREATE TABLE recipe_ingredients (
  recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  ingredient_id BIGINT NOT NULL REFERENCES ingredients(id),
  quantity NUMERIC(10,2),
  unit TEXT,
  PRIMARY KEY(recipe_id, ingredient_id)
);

CREATE TABLE employee_roles (
  id BIGSERIAL PRIMARY KEY,
  role_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  duties JSONB NOT NULL DEFAULT '[]'::jsonb
);

CREATE TABLE levels (
  id BIGSERIAL PRIMARY KEY,
  version_id BIGINT REFERENCES game_versions(id),
  level_number INTEGER NOT NULL,
  requirements JSONB NOT NULL DEFAULT '{}'::jsonb,
  rewards JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(version_id, level_number)
);

CREATE TABLE achievements (
  id BIGSERIAL PRIMARY KEY,
  canonical_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  requirements JSONB NOT NULL DEFAULT '{}'::jsonb,
  rewards JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE mechanics (
  id BIGSERIAL PRIMARY KEY,
  mechanic_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  description TEXT,
  evidence_status TEXT NOT NULL DEFAULT 'provisional'
);

CREATE TABLE events (
  id BIGSERIAL PRIMARY KEY,
  event_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  version_id BIGINT REFERENCES game_versions(id),
  notes TEXT
);

CREATE TABLE quests (
  id BIGSERIAL PRIMARY KEY,
  quest_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  objectives JSONB NOT NULL DEFAULT '[]'::jsonb,
  rewards JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE record_sources (
  id BIGSERIAL PRIMARY KEY,
  record_type TEXT NOT NULL,
  record_id BIGINT NOT NULL,
  source_id BIGINT NOT NULL REFERENCES sources(id),
  version_id BIGINT REFERENCES game_versions(id),
  confidence TEXT NOT NULL DEFAULT 'provisional',
  locator TEXT,
  notes TEXT
);

CREATE INDEX idx_assets_version ON assets(version_id);
CREATE INDEX idx_item_version_data_version ON item_version_data(version_id);
CREATE INDEX idx_recipes_version ON recipes(version_id);
CREATE INDEX idx_record_sources_record ON record_sources(record_type, record_id);

-- Dish-specific progression reference. This is a reconstruction schema,
-- not a recovered table from the original Playfish service.
CREATE TABLE dish_level_progression (
  dish_level INTEGER PRIMARY KEY CHECK (dish_level BETWEEN 1 AND 10),
  title TEXT NOT NULL,
  gourmet_points_per_customer NUMERIC(4,1),
  gourmet_points_on_level_up INTEGER,
  plate_appearance TEXT,
  evidence_status TEXT NOT NULL DEFAULT 'provisional'
);

-- Ingredient costs required to reach a target dish level.
-- Keep source/version provenance; do not assume all dishes share one rule.
CREATE TABLE recipe_upgrade_requirements (
  recipe_id BIGINT NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  ingredient_id BIGINT NOT NULL REFERENCES ingredients(id),
  target_level INTEGER NOT NULL CHECK (target_level BETWEEN 1 AND 10),
  quantity NUMERIC(10,2) NOT NULL,
  quantity_status TEXT NOT NULL DEFAULT 'provisional',
  version_id BIGINT REFERENCES game_versions(id),
  PRIMARY KEY (recipe_id, ingredient_id, target_level, version_id)
);
