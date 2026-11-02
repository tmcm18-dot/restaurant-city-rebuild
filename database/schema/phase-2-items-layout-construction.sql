-- Restaurant City Rebuild
-- Phase 2 / Block 7: item catalog extensions, room layout and construction.
-- Depends on rc2 content and player/restaurant state schemas.
-- Existing item_versions, placed_items, placed_item_cells, restaurant_floors,
-- restaurant_tiles, inventory_items and placement_checks remain the core tables.
-- This file adds versioned spatial/functional metadata and construction history.

CREATE TABLE rc2.item_footprint_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id) ON DELETE CASCADE,
  profile_key TEXT NOT NULL DEFAULT 'default',
  footprint_width SMALLINT NOT NULL CHECK (footprint_width >= 1),
  footprint_height SMALLINT NOT NULL CHECK (footprint_height >= 1),
  pivot_x NUMERIC(8,3) NOT NULL DEFAULT 0,
  pivot_y NUMERIC(8,3) NOT NULL DEFAULT 0,
  rotation_mode TEXT NOT NULL DEFAULT 'quarter_turn'
    CHECK (rotation_mode IN ('fixed','quarter_turn','free','mirrored','unknown')),
  rotation_footprints JSONB NOT NULL DEFAULT '{}'::jsonb,
  height_units NUMERIC(8,3) CHECK (height_units IS NULL OR height_units >= 0),
  blocks_movement BOOLEAN NOT NULL DEFAULT true,
  blocks_placement BOOLEAN NOT NULL DEFAULT true,
  profile_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(item_version_id, profile_key)
);

CREATE TABLE rc2.item_function_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id) ON DELETE CASCADE,
  function_key TEXT NOT NULL,
  function_category TEXT NOT NULL
    CHECK (function_category IN ('cooking','service','seating','decoration','navigation','storage','expansion','other')),
  function_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  requires_employee BOOLEAN,
  requires_customer BOOLEAN,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(item_version_id, function_key)
);

CREATE TABLE rc2.item_visual_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id) ON DELETE CASCADE,
  asset_id BIGINT REFERENCES rc2.assets(id),
  visual_key TEXT NOT NULL DEFAULT 'default',
  render_layer TEXT,
  draw_priority INTEGER,
  anchor_offset_x NUMERIC(10,3) NOT NULL DEFAULT 0,
  anchor_offset_y NUMERIC(10,3) NOT NULL DEFAULT 0,
  visual_state JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(item_version_id, visual_key)
);

CREATE TABLE rc2.placed_item_state_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  placed_item_id BIGINT NOT NULL REFERENCES rc2.placed_items(id) ON DELETE CASCADE,
  event_type TEXT NOT NULL
    CHECK (event_type IN ('placed','moved','rotated','upgraded','configured','stored','removed','restored')),
  previous_state JSONB NOT NULL DEFAULT '{}'::jsonb,
  next_state JSONB NOT NULL DEFAULT '{}'::jsonb,
  actor_player_id BIGINT REFERENCES rc2.players(id),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE
);

CREATE INDEX idx_placed_item_state_history
  ON rc2.placed_item_state_events(placed_item_id, occurred_at DESC);

CREATE TABLE rc2.surface_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  surface_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  surface_type TEXT NOT NULL
    CHECK (surface_type IN ('floor','wall','border','terrain','other')),
  price_coins NUMERIC(12,2) CHECK (price_coins IS NULL OR price_coins >= 0),
  price_premium NUMERIC(12,2) CHECK (price_premium IS NULL OR price_premium >= 0),
  unlock_level INTEGER CHECK (unlock_level IS NULL OR unlock_level >= 1),
  asset_id BIGINT REFERENCES rc2.assets(id),
  surface_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, surface_key)
);

CREATE TABLE rc2.restaurant_surface_placements (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  floor_id BIGINT NOT NULL REFERENCES rc2.restaurant_floors(id) ON DELETE CASCADE,
  surface_definition_id BIGINT NOT NULL REFERENCES rc2.surface_definitions(id),
  surface_type TEXT NOT NULL CHECK (surface_type IN ('floor','wall','border','terrain')),
  tile_x SMALLINT,
  tile_y SMALLINT,
  segment_key TEXT,
  placement_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  placed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (
    (surface_type = 'wall' AND segment_key IS NOT NULL) OR
    (surface_type <> 'wall' AND tile_x IS NOT NULL AND tile_y IS NOT NULL)
  )
);

CREATE INDEX idx_surface_placements_floor
  ON rc2.restaurant_surface_placements(floor_id, surface_type);

CREATE TABLE rc2.restaurant_expansion_definitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  expansion_key TEXT NOT NULL,
  display_name TEXT NOT NULL,
  expansion_type TEXT NOT NULL
    CHECK (expansion_type IN ('plot_width','plot_height','floor','room','other')),
  width_delta SMALLINT NOT NULL DEFAULT 0 CHECK (width_delta >= 0),
  height_delta SMALLINT NOT NULL DEFAULT 0 CHECK (height_delta >= 0),
  floor_delta SMALLINT NOT NULL DEFAULT 0 CHECK (floor_delta >= 0),
  price_coins NUMERIC(14,2) CHECK (price_coins IS NULL OR price_coins >= 0),
  price_premium NUMERIC(14,2) CHECK (price_premium IS NULL OR price_premium >= 0),
  required_level INTEGER CHECK (required_level IS NULL OR required_level >= 1),
  eligibility_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, expansion_key)
);

CREATE TABLE rc2.restaurant_expansion_purchases (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  expansion_definition_id BIGINT NOT NULL REFERENCES rc2.restaurant_expansion_definitions(id),
  purchased_by_player_id BIGINT NOT NULL REFERENCES rc2.players(id),
  purchase_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (purchase_status IN ('pending','applied','rejected','refunded')),
  price_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  previous_dimensions JSONB NOT NULL DEFAULT '{}'::jsonb,
  resulting_dimensions JSONB NOT NULL DEFAULT '{}'::jsonb,
  purchased_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  applied_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (applied_at IS NULL OR applied_at >= purchased_at)
);

CREATE TABLE rc2.restaurant_layout_snapshots (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  floor_id BIGINT REFERENCES rc2.restaurant_floors(id) ON DELETE SET NULL,
  snapshot_reason TEXT NOT NULL
    CHECK (snapshot_reason IN ('manual_save','pre_expansion','post_expansion','restore_point','migration','other')),
  layout_version INTEGER NOT NULL DEFAULT 1 CHECK (layout_version >= 1),
  layout_data JSONB NOT NULL,
  created_by_player_id BIGINT REFERENCES rc2.players(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  checksum_sha256 CHAR(64),
  notes TEXT
);

CREATE INDEX idx_layout_snapshots_restaurant_time
  ON rc2.restaurant_layout_snapshots(restaurant_id, created_at DESC);

CREATE TABLE rc2.item_placement_audit (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id),
  floor_id BIGINT NOT NULL REFERENCES rc2.restaurant_floors(id),
  anchor_x SMALLINT NOT NULL,
  anchor_y SMALLINT NOT NULL,
  rotation SMALLINT NOT NULL CHECK (rotation IN (0,90,180,270)),
  validation_status TEXT NOT NULL CHECK (validation_status IN ('accepted','rejected')),
  failure_codes TEXT[] NOT NULL DEFAULT '{}',
  checked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  request_key TEXT NOT NULL UNIQUE
);

-- Application/transaction invariants:
-- 1. Item dimensions and rotation footprints are resolved from the active item version.
-- 2. Generate placed_item_cells for every occupied tile in the same transaction as placement.
--    Its primary key prevents two objects from occupying the same floor cell.
-- 3. Validate floor ownership, floor bounds, plot bounds, terrain and walkability.
-- 4. Apply rotation and anchor/pivot offsets consistently with the selected build profile.
-- 5. Keep inventory_items, inventory_movements and placed_items in sync atomically.
-- 6. An expansion purchase must update restaurant/floor/tile dimensions and its ledger atomically.
-- 7. Render order is a presentation concern; preserve version-specific draw-priority evidence.
-- 8. Never infer missing assets, dimensions, prices or unlock levels from placeholder values.
