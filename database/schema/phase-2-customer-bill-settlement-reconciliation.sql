-- Restaurant City Rebuild
-- Phase 2 / Block 35: NPC bill settlement and revenue reconciliation.
-- Proposed accounting extension; no undocumented historical payment UI or method is presumed.
-- Reuses customer_orders, customer_visits, restaurant_financial_events and customer_tips.

CREATE TABLE rc2.customer_bill_settlements (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_visit_id BIGINT NOT NULL UNIQUE
    REFERENCES rc2.customer_visits(id) ON DELETE RESTRICT,
  restaurant_session_id BIGINT NOT NULL
    REFERENCES rc2.restaurant_sessions(id) ON DELETE RESTRICT,
  restaurant_id BIGINT NOT NULL
    REFERENCES rc2.restaurants(id) ON DELETE RESTRICT,
  settlement_status TEXT NOT NULL DEFAULT 'pending'
    CHECK (settlement_status IN ('pending','settled','partially_refunded','refunded','voided','failed','disputed')),
  currency_code TEXT NOT NULL,
  amount_due NUMERIC(18,2) NOT NULL CHECK (amount_due >= 0),
  amount_paid NUMERIC(18,2) NOT NULL DEFAULT 0 CHECK (amount_paid >= 0),
  amount_refunded NUMERIC(18,2) NOT NULL DEFAULT 0 CHECK (amount_refunded >= 0),
  settlement_method_key TEXT,
  financial_event_id BIGINT UNIQUE
    REFERENCES rc2.restaurant_financial_events(id) ON DELETE RESTRICT,
  opened_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  settled_at TIMESTAMPTZ,
  closed_at TIMESTAMPTZ,
  settlement_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  CHECK (amount_refunded <= amount_paid),
  CHECK (settled_at IS NULL OR settled_at >= opened_at),
  CHECK (closed_at IS NULL OR closed_at >= opened_at),
  CHECK (settlement_status <> 'settled' OR amount_paid = amount_due),
  CHECK (settlement_status <> 'refunded' OR amount_refunded = amount_paid)
);

CREATE TABLE rc2.customer_bill_settlement_lines (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  settlement_id BIGINT NOT NULL
    REFERENCES rc2.customer_bill_settlements(id) ON DELETE CASCADE,
  customer_order_id BIGINT NOT NULL
    REFERENCES rc2.customer_orders(id) ON DELETE RESTRICT,
  quantity_snapshot INTEGER NOT NULL CHECK (quantity_snapshot > 0),
  line_amount NUMERIC(18,2) NOT NULL CHECK (line_amount >= 0),
  line_snapshot JSONB NOT NULL DEFAULT '{}'::jsonb,
  idempotency_key TEXT NOT NULL UNIQUE,
  UNIQUE(settlement_id, customer_order_id)
);

CREATE INDEX idx_bill_settlements_restaurant_time
  ON rc2.customer_bill_settlements(restaurant_id, opened_at DESC);

CREATE INDEX idx_bill_settlement_lines_order
  ON rc2.customer_bill_settlement_lines(customer_order_id);

-- Accounting and lifecycle invariants:
-- 1. One canonical bill is recorded per customer_visit; the visit may contain multiple orders.
-- 2. Settlement line amounts are immutable snapshots, not recalculated from mutable menu prices.
--    Define whether customer_orders.price is unit or extended price before deriving line_amount.
-- 3. Only eligible completed/served orders may be included; exact eligibility is versioned policy.
-- 4. The settlement currency must match the applicable game-version currency definition.
-- 5. On settlement, insert/link the appropriate restaurant_financial_events row atomically.
--    Its event_type/direction must be sale/income under the agreed accounting mapping.
-- 6. Refunds and reversals must be represented by financial events; never rewrite prior amounts.
-- 7. customer_tips remains a separate gratuity record. Do not merge tips into bill totals or
--    create a second tip ledger; reconcile its wallet and financial event links exactly once.
-- 8. Do not treat NPC payment as a player wallet transaction unless source evidence and
--    currency ownership explicitly require it.
-- 9. settlement_method_key is an extensible code, not evidence that cash/card/checkout choices
--    existed in the original game.
-- 10. Enforce visit/session/restaurant consistency, order ownership, allowed state transitions,
--     exact financial-event linkage and idempotent settlement/refund in transaction logic.
-- 11. This DDL is not executed. Validate migration order and reconciliation in PostgreSQL.
