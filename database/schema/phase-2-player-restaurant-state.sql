-- Restaurant City Rebuild
-- Phase 2: player, restaurant state, economy and simulation model
-- Depends on database/schema/phase-2-content-model-v2.sql (schema rc2).
-- Reconstruction design only; not the original Playfish database.

CREATE TABLE rc2.players (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  public_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  account_status TEXT NOT NULL DEFAULT 'active'
    CHECK (account_status IN ('active','suspended','deleted','test')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen_at TIMESTAMPTZ,
  profile_data JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE rc2.player_auth_identities (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  provider TEXT NOT NULL,
  provider_subject TEXT NOT NULL,
  linked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(provider, provider_subject),
  UNIQUE(player_id, provider)
);

CREATE TABLE rc2.player_relationships (
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  other_player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  relationship_type TEXT NOT NULL
    CHECK (relationship_type IN ('friend','blocked','followed','neighbor')),
  status TEXT NOT NULL DEFAULT 'active'
    CHECK (status IN ('pending','active','rejected','removed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY(player_id, other_player_id, relationship_type),
  CHECK (player_id <> other_player_id)
);

CREATE TABLE rc2.player_progress (
  player_id BIGINT PRIMARY KEY REFERENCES rc2.players(id) ON DELETE CASCADE,
  player_level INTEGER NOT NULL DEFAULT 1 CHECK (player_level >= 1),
  experience_points BIGINT NOT NULL DEFAULT 0 CHECK (experience_points >= 0),
  gourmet_points BIGINT NOT NULL DEFAULT 0 CHECK (gourmet_points >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE rc2.restaurants (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  public_key TEXT NOT NULL UNIQUE,
  owner_player_id BIGINT NOT NULL REFERENCES rc2.players(id),
  display_name TEXT NOT NULL,
  restaurant_level INTEGER NOT NULL DEFAULT 1 CHECK (restaurant_level >= 1),
  plot_width SMALLINT NOT NULL DEFAULT 20 CHECK (plot_width BETWEEN 1 AND 100),
  plot_height SMALLINT NOT NULL DEFAULT 20 CHECK (plot_height BETWEEN 1 AND 100),
  floor_count SMALLINT NOT NULL DEFAULT 1 CHECK (floor_count >= 1),
  restaurant_status TEXT NOT NULL DEFAULT 'closed'
    CHECK (restaurant_status IN ('closed','open','paused','maintenance')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_restaurants_owner ON rc2.restaurants(owner_player_id);

CREATE TABLE rc2.restaurant_floors (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  floor_number SMALLINT NOT NULL CHECK (floor_number >= 0),
  width SMALLINT NOT NULL CHECK (width BETWEEN 1 AND 100),
  height SMALLINT NOT NULL CHECK (height BETWEEN 1 AND 100),
  floor_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(restaurant_id, floor_number)
);

CREATE TABLE rc2.restaurant_tiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  floor_id BIGINT NOT NULL REFERENCES rc2.restaurant_floors(id) ON DELETE CASCADE,
  tile_x SMALLINT NOT NULL CHECK (tile_x >= 0),
  tile_y SMALLINT NOT NULL CHECK (tile_y >= 0),
  terrain_key TEXT,
  walkable BOOLEAN NOT NULL DEFAULT true,
  tile_metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  UNIQUE(floor_id, tile_x, tile_y)
);

CREATE TABLE rc2.placed_items (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  floor_id BIGINT NOT NULL REFERENCES rc2.restaurant_floors(id),
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id),
  anchor_x SMALLINT NOT NULL CHECK (anchor_x >= 0),
  anchor_y SMALLINT NOT NULL CHECK (anchor_y >= 0),
  rotation SMALLINT NOT NULL DEFAULT 0 CHECK (rotation IN (0,90,180,270)),
  instance_state JSONB NOT NULL DEFAULT '{}'::jsonb,
  placed_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (floor_id IS NOT NULL)
);

CREATE INDEX idx_placed_items_restaurant_floor ON rc2.placed_items(restaurant_id, floor_id);
CREATE INDEX idx_placed_items_item_version ON rc2.placed_items(item_version_id);

-- Occupied cells are materialized to validate multi-tile footprints and collisions.
CREATE TABLE rc2.placed_item_cells (
  placed_item_id BIGINT NOT NULL REFERENCES rc2.placed_items(id) ON DELETE CASCADE,
  floor_id BIGINT NOT NULL REFERENCES rc2.restaurant_floors(id) ON DELETE CASCADE,
  tile_x SMALLINT NOT NULL CHECK (tile_x >= 0),
  tile_y SMALLINT NOT NULL CHECK (tile_y >= 0),
  PRIMARY KEY(floor_id, tile_x, tile_y),
  UNIQUE(placed_item_id, tile_x, tile_y)
);

CREATE TABLE rc2.employee_roles_v2 (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  role_key TEXT NOT NULL UNIQUE,
  display_name TEXT NOT NULL,
  duties JSONB NOT NULL DEFAULT '[]'::jsonb
);

CREATE TABLE rc2.employees (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  role_id BIGINT NOT NULL REFERENCES rc2.employee_roles_v2(id),
  display_name TEXT NOT NULL,
  employee_level INTEGER NOT NULL DEFAULT 1 CHECK (employee_level >= 1),
  movement_speed NUMERIC(8,3),
  current_state TEXT NOT NULL DEFAULT 'idle',
  assigned_floor_id BIGINT REFERENCES rc2.restaurant_floors(id),
  assigned_x SMALLINT,
  assigned_y SMALLINT,
  is_active BOOLEAN NOT NULL DEFAULT true,
  attributes JSONB NOT NULL DEFAULT '{}'::jsonb,
  hired_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_employees_restaurant ON rc2.employees(restaurant_id);

CREATE TABLE rc2.inventory_items (
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id),
  quantity NUMERIC(14,3) NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY(restaurant_id, item_version_id)
);

CREATE TABLE rc2.inventory_ingredients (
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id),
  quantity NUMERIC(14,3) NOT NULL DEFAULT 0 CHECK (quantity >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY(restaurant_id, ingredient_version_id)
);

CREATE TABLE rc2.wallets (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  currency_code TEXT NOT NULL,
  balance NUMERIC(18,2) NOT NULL DEFAULT 0 CHECK (balance >= 0),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(player_id, currency_code)
);

CREATE TABLE rc2.wallet_transactions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  wallet_id BIGINT NOT NULL REFERENCES rc2.wallets(id),
  transaction_type TEXT NOT NULL
    CHECK (transaction_type IN ('earn','spend','purchase','refund','grant','adjustment')),
  amount NUMERIC(18,2) NOT NULL CHECK (amount > 0),
  balance_after NUMERIC(18,2) NOT NULL CHECK (balance_after >= 0),
  idempotency_key TEXT NOT NULL UNIQUE,
  reference_type TEXT,
  reference_key TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  notes TEXT
);

CREATE INDEX idx_wallet_transactions_wallet_time ON rc2.wallet_transactions(wallet_id, created_at DESC);

CREATE TABLE rc2.player_unlocks (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  player_id BIGINT NOT NULL REFERENCES rc2.players(id) ON DELETE CASCADE,
  unlock_type TEXT NOT NULL
    CHECK (unlock_type IN ('recipe','item','ingredient','employee','floor','feature','other')),
  target_key TEXT NOT NULL,
  unlocked_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  source_reason TEXT,
  UNIQUE(player_id, unlock_type, target_key)
);

CREATE TABLE rc2.restaurant_recipe_progress (
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  recipe_version_id BIGINT NOT NULL REFERENCES rc2.recipe_versions(id),
  dish_level SMALLINT NOT NULL DEFAULT 0 CHECK (dish_level BETWEEN 0 AND 10),
  times_served BIGINT NOT NULL DEFAULT 0 CHECK (times_served >= 0),
  learned_at TIMESTAMPTZ,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY(restaurant_id, recipe_version_id)
);

CREATE TABLE rc2.restaurant_sessions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  opened_at TIMESTAMPTZ NOT NULL,
  scheduled_close_at TIMESTAMPTZ,
  closed_at TIMESTAMPTZ,
  session_status TEXT NOT NULL DEFAULT 'open'
    CHECK (session_status IN ('open','closed','interrupted','resolved')),
  simulation_seed BIGINT,
  result_summary JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (scheduled_close_at IS NULL OR scheduled_close_at >= opened_at),
  CHECK (closed_at IS NULL OR closed_at >= opened_at)
);

CREATE INDEX idx_restaurant_sessions_open ON rc2.restaurant_sessions(restaurant_id, session_status);

CREATE TABLE rc2.customer_visits (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  customer_type TEXT,
  arrival_at TIMESTAMPTZ NOT NULL,
  departure_at TIMESTAMPTZ,
  satisfaction SMALLINT CHECK (satisfaction BETWEEN 0 AND 100),
  spend_amount NUMERIC(12,2) CHECK (spend_amount IS NULL OR spend_amount >= 0),
  visit_state TEXT NOT NULL DEFAULT 'queued',
  customer_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (departure_at IS NULL OR departure_at >= arrival_at)
);

CREATE TABLE rc2.customer_orders (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_visit_id BIGINT NOT NULL REFERENCES rc2.customer_visits(id) ON DELETE CASCADE,
  recipe_version_id BIGINT REFERENCES rc2.recipe_versions(id),
  quantity SMALLINT NOT NULL DEFAULT 1 CHECK (quantity > 0),
  order_status TEXT NOT NULL DEFAULT 'queued'
    CHECK (order_status IN ('queued','cooking','ready','served','cancelled','failed')),
  ordered_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  price NUMERIC(12,2) CHECK (price IS NULL OR price >= 0)
);

CREATE TABLE rc2.simulation_tasks (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  session_id BIGINT NOT NULL REFERENCES rc2.restaurant_sessions(id) ON DELETE CASCADE,
  task_type TEXT NOT NULL,
  actor_type TEXT NOT NULL CHECK (actor_type IN ('employee','customer','system')),
  actor_id BIGINT,
  task_status TEXT NOT NULL DEFAULT 'queued'
    CHECK (task_status IN ('queued','running','completed','cancelled','failed')),
  scheduled_at TIMESTAMPTZ NOT NULL,
  started_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  task_payload JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (completed_at IS NULL OR started_at IS NULL OR completed_at >= started_at)
);

CREATE INDEX idx_simulation_tasks_due ON rc2.simulation_tasks(task_status, scheduled_at);

-- Inventory audit trail; current quantity tables are projections of these movements.
CREATE TABLE rc2.inventory_movements (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  stock_type TEXT NOT NULL CHECK (stock_type IN ('item','ingredient')),
  stock_version_id BIGINT NOT NULL,
  movement_type TEXT NOT NULL
    CHECK (movement_type IN ('grant','purchase','consume','sell','reward','adjustment','placement','removal')),
  quantity_delta NUMERIC(14,3) NOT NULL CHECK (quantity_delta <> 0),
  reference_type TEXT,
  reference_key TEXT,
  idempotency_key TEXT NOT NULL UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  notes TEXT
);

CREATE INDEX idx_inventory_movements_restaurant_time ON rc2.inventory_movements(restaurant_id, created_at DESC);

-- Validation notes:
-- 1. placed_item_cells must be generated from item footprint + rotation in a transaction.
-- 2. A trigger/service must ensure placed_item.floor_id belongs to placed_item.restaurant_id.
-- 3. inventory_movements.stock_version_id must resolve to item_versions or ingredient_versions
--    according to stock_type; enforce in application validation or split typed movement tables.
-- 4. wallet balance updates and ledger insertion must be atomic and idempotent.
-- 5. Simulation is server-authoritative; client animations are presentation, not proof of rewards.
