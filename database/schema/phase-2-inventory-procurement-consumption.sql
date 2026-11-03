-- Restaurant City Rebuild
-- Phase 2 / Block 9: inventory, ingredients, procurement and consumption.
-- Extensions only. Base stock projections and generic ledger already exist in
-- phase-2-player-restaurant-state.sql. Recipe requirements are in the content model.
-- No historical quantities, prices, storage limits or shop rules are seeded here.

CREATE TABLE rc2.inventory_capacity_profiles (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  game_version_id BIGINT NOT NULL REFERENCES rc2.game_versions(id),
  capacity_key TEXT NOT NULL,
  capacity_scope TEXT NOT NULL
    CHECK (capacity_scope IN ('restaurant','ingredient_stock','item_stock','storage_item','other')),
  capacity_rules JSONB NOT NULL DEFAULT '{}'::jsonb,
  verification_status TEXT NOT NULL DEFAULT 'provisional'
    CHECK (verification_status IN ('confirmed','corroborated','provisional','disputed','pending')),
  evidence_record_id BIGINT REFERENCES rc2.evidence_records(id),
  UNIQUE(game_version_id, capacity_key)
);

CREATE TABLE rc2.restaurant_inventory_profiles (
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  capacity_profile_id BIGINT NOT NULL REFERENCES rc2.inventory_capacity_profiles(id),
  profile_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  effective_from TIMESTAMPTZ NOT NULL DEFAULT now(),
  effective_until TIMESTAMPTZ,
  PRIMARY KEY(restaurant_id, capacity_profile_id, effective_from),
  CHECK (effective_until IS NULL OR effective_until > effective_from)
);

CREATE TABLE rc2.inventory_stock_snapshots (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  snapshot_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  source_type TEXT NOT NULL
    CHECK (source_type IN ('scheduled','session_open','session_close','manual','migration','reconciliation')),
  ingredient_quantities JSONB NOT NULL DEFAULT '{}'::jsonb,
  item_quantities JSONB NOT NULL DEFAULT '{}'::jsonb,
  checksum_sha256 CHAR(64),
  notes TEXT
);

CREATE INDEX idx_inventory_snapshots_restaurant_time
  ON rc2.inventory_stock_snapshots(restaurant_id, snapshot_at DESC);

CREATE TABLE rc2.ingredient_acquisitions (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id),
  acquisition_type TEXT NOT NULL
    CHECK (acquisition_type IN ('shop_purchase','reward','gift','event','admin_grant','migration','other')),
  quantity NUMERIC(14,3) NOT NULL CHECK (quantity > 0),
  currency_code TEXT,
  total_cost NUMERIC(18,2) CHECK (total_cost IS NULL OR total_cost >= 0),
  shop_purchase_id BIGINT REFERENCES rc2.shop_purchases(id) ON DELETE SET NULL,
  reward_grant_id BIGINT REFERENCES rc2.reward_grants(id) ON DELETE SET NULL,
  inventory_movement_id BIGINT NOT NULL REFERENCES rc2.inventory_movements(id),
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE,
  acquisition_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (total_cost IS NULL OR currency_code IS NOT NULL)
);

CREATE INDEX idx_ingredient_acquisitions_restaurant_time
  ON rc2.ingredient_acquisitions(restaurant_id, acquired_at DESC);

CREATE TABLE rc2.inventory_reservations (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id),
  service_job_id BIGINT REFERENCES rc2.service_jobs(id) ON DELETE CASCADE,
  customer_order_id BIGINT REFERENCES rc2.customer_orders(id) ON DELETE CASCADE,
  quantity_reserved NUMERIC(14,3) NOT NULL CHECK (quantity_reserved > 0),
  reservation_status TEXT NOT NULL DEFAULT 'active'
    CHECK (reservation_status IN ('active','consumed','released','expired','cancelled')),
  reserved_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  reservation_data JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (resolved_at IS NULL OR resolved_at >= reserved_at),
  CHECK (service_job_id IS NOT NULL OR customer_order_id IS NOT NULL)
);

CREATE INDEX idx_inventory_reservations_active
  ON rc2.inventory_reservations(restaurant_id, ingredient_version_id)
  WHERE reservation_status = 'active';

CREATE TABLE rc2.recipe_consumption_runs (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  session_id BIGINT REFERENCES rc2.restaurant_sessions(id) ON DELETE SET NULL,
  service_job_id BIGINT REFERENCES rc2.service_jobs(id) ON DELETE SET NULL,
  customer_order_id BIGINT REFERENCES rc2.customer_orders(id) ON DELETE SET NULL,
  recipe_version_id BIGINT NOT NULL REFERENCES rc2.recipe_versions(id),
  servings SMALLINT NOT NULL DEFAULT 1 CHECK (servings > 0),
  run_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (run_status IN ('pending','reserved','consumed','released','failed','cancelled')),
  started_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  idempotency_key TEXT NOT NULL UNIQUE,
  recipe_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  CHECK (service_job_id IS NOT NULL OR customer_order_id IS NOT NULL),
  CHECK (completed_at IS NULL OR completed_at >= started_at)
);

CREATE INDEX idx_recipe_consumption_order
  ON rc2.recipe_consumption_runs(customer_order_id);

CREATE TABLE rc2.recipe_consumption_lines (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  consumption_run_id BIGINT NOT NULL REFERENCES rc2.recipe_consumption_runs(id) ON DELETE CASCADE,
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id),
  source_recipe_ingredient_type TEXT NOT NULL DEFAULT 'prepare'
    CHECK (source_recipe_ingredient_type IN ('prepare','serve','other')),
  required_quantity NUMERIC(14,3) NOT NULL CHECK (required_quantity > 0),
  reserved_quantity NUMERIC(14,3) NOT NULL DEFAULT 0 CHECK (reserved_quantity >= 0),
  consumed_quantity NUMERIC(14,3) NOT NULL DEFAULT 0 CHECK (consumed_quantity >= 0),
  inventory_movement_id BIGINT REFERENCES rc2.inventory_movements(id),
  UNIQUE(consumption_run_id, ingredient_version_id, source_recipe_ingredient_type),
  CHECK (reserved_quantity <= required_quantity),
  CHECK (consumed_quantity <= reserved_quantity)
);

CREATE TABLE rc2.inventory_reconciliation_events (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  restaurant_id BIGINT NOT NULL REFERENCES rc2.restaurants(id) ON DELETE CASCADE,
  stock_type TEXT NOT NULL CHECK (stock_type IN ('ingredient','item')),
  stock_version_id BIGINT NOT NULL,
  expected_quantity NUMERIC(14,3) NOT NULL CHECK (expected_quantity >= 0),
  observed_quantity NUMERIC(14,3) NOT NULL CHECK (observed_quantity >= 0),
  difference_quantity NUMERIC(14,3) NOT NULL,
  resolution_type TEXT NOT NULL
    CHECK (resolution_type IN ('none','adjustment','restore_snapshot','investigation','other')),
  inventory_movement_id BIGINT REFERENCES rc2.inventory_movements(id),
  reconciled_by_player_id BIGINT REFERENCES rc2.players(id),
  occurred_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  idempotency_key TEXT NOT NULL UNIQUE,
  notes TEXT,
  CHECK (difference_quantity = observed_quantity - expected_quantity)
);

CREATE INDEX idx_inventory_reconciliation_time
  ON rc2.inventory_reconciliation_events(restaurant_id, occurred_at DESC);

-- Typed references make the generic inventory_movements.stock_version_id auditable.
-- Exactly one typed target must be recorded for each movement by the application layer.
CREATE TABLE rc2.inventory_movement_ingredient_refs (
  inventory_movement_id BIGINT PRIMARY KEY
    REFERENCES rc2.inventory_movements(id) ON DELETE CASCADE,
  ingredient_version_id BIGINT NOT NULL REFERENCES rc2.ingredient_versions(id)
);

CREATE TABLE rc2.inventory_movement_item_refs (
  inventory_movement_id BIGINT PRIMARY KEY
    REFERENCES rc2.inventory_movements(id) ON DELETE CASCADE,
  item_version_id BIGINT NOT NULL REFERENCES rc2.item_versions(id)
);

-- Operational invariants to enforce in transaction/service code:
-- 1. inventory_ingredients and inventory_items are current-balance projections;
--    inventory_movements is the append-only movement ledger.
-- 2. Every movement must have exactly one typed reference matching stock_type and stock_version_id.
-- 3. Acquisition creation, wallet debit (if any), stock increment and movement insert are atomic.
-- 4. Reserve stock before preparation; reject or queue a job if available stock is insufficient.
-- 5. Available stock = on-hand quantity minus active reservations; never allow a negative result.
-- 6. Consume only recipe ingredients with the applicable prepare/serve requirement and the
--    active recipe version. Quantities are read from recipe_ingredients; do not hardcode them.
-- 7. On cancellation/failure, release reservations or record consumed stock explicitly; do not
--    silently restore ingredients that were already consumed.
-- 8. Placing an item transfers it from inventory_items to placed_items atomically; storing or
--    removing it reverses that transfer exactly once.
-- 9. Capacity is enforced only when a verified capacity profile exists for the active build.
-- 10. Reconciliation never overwrites the ledger; it records a correcting movement.
-- 11. Idempotency keys prevent duplicate purchases, grants, reservations and consumption.
-- 12. Cross-check acquisition, shop purchase, reward grant, wallet transaction and financial
--     event references in integration tests before enabling live simulation.
