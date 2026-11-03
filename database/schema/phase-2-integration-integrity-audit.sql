-- Restaurant City Rebuild
-- Phase 2 / Block 36: read-only integration audit for blocks 34 and 35.
-- Run AFTER applying the full Phase 2 schema in a disposable PostgreSQL database.
-- This script does not create or modify application data or schema objects.

DO $audit$
DECLARE
  required_table TEXT;
  required_tables TEXT[] := ARRAY[
    'customer_seating_groups',
    'customer_seating_group_members',
    'restaurant_table_assignments',
    'restaurant_table_turnover_events',
    'customer_bill_settlements',
    'customer_bill_settlement_lines',
    'actor_reservations',
    'service_stations',
    'customer_visits',
    'customer_orders',
    'restaurant_financial_events',
    'customer_tips'
  ];
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname = 'rc2') THEN
    RAISE EXCEPTION 'Missing schema rc2; apply the Phase 2 base migration first';
  END IF;

  FOREACH required_table IN ARRAY required_tables LOOP
    IF to_regclass(format('rc2.%I', required_table)) IS NULL THEN
      RAISE EXCEPTION 'Missing required Phase 2 table: rc2.%', required_table;
    END IF;
  END LOOP;
END
$audit$;

-- Required partial/unique indexes for concurrency and idempotency.
DO $audit$
DECLARE
  required_index TEXT;
  required_indexes TEXT[] := ARRAY[
    'uq_active_customer_seating_group_member',
    'uq_active_table_assignment_per_group',
    'uq_active_table_assignment_per_station',
    'uq_active_actor_reservation',
    'uq_active_queue_seating_link',
    'uq_active_seating_reservation_link'
  ];
BEGIN
  FOREACH required_index IN ARRAY required_indexes LOOP
    IF NOT EXISTS (
      SELECT 1
      FROM pg_class c
      JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'rc2' AND c.relname = required_index AND c.relkind = 'i'
    ) THEN
      RAISE EXCEPTION 'Missing required concurrency index: rc2.%', required_index;
    END IF;
  END LOOP;
END
$audit$;

-- Report FK definitions for manual review of cross-domain consistency.
SELECT
  conrelid::regclass AS source_table,
  conname AS constraint_name,
  confrelid::regclass AS referenced_table,
  pg_get_constraintdef(oid) AS definition,
  convalidated AS validated
FROM pg_constraint
WHERE contype = 'f'
  AND connamespace = 'rc2'::regnamespace
  AND conrelid IN (
    'rc2.customer_seating_groups'::regclass,
    'rc2.customer_seating_group_members'::regclass,
    'rc2.restaurant_table_assignments'::regclass,
    'rc2.restaurant_table_turnover_events'::regclass,
    'rc2.customer_bill_settlements'::regclass,
    'rc2.customer_bill_settlement_lines'::regclass
  )
ORDER BY source_table::text, constraint_name;

-- Report check constraints and index definitions for inspection.
SELECT
  c.relname AS table_name,
  con.conname AS constraint_name,
  pg_get_constraintdef(con.oid) AS definition,
  con.convalidated AS validated
FROM pg_constraint con
JOIN pg_class c ON c.oid = con.conrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'rc2'
  AND c.relname = ANY (ARRAY[
    'customer_seating_groups','customer_seating_group_members',
    'restaurant_table_assignments','restaurant_table_turnover_events',
    'customer_bill_settlements','customer_bill_settlement_lines'
  ])
ORDER BY c.relname, con.conname;

SELECT
  tablename,
  indexname,
  indexdef
FROM pg_indexes
WHERE schemaname = 'rc2'
  AND tablename = ANY (ARRAY[
    'customer_seating_group_members','restaurant_table_assignments',
    'customer_bill_settlements','customer_bill_settlement_lines',
    'actor_reservations','customer_queue_seating_links'
  ])
ORDER BY tablename, indexname;

-- Expected operational reconciliation checks after representative fixture data is loaded:
-- A. No visit has more than one active seating-group membership.
-- B. No table station has more than one active table assignment.
-- C. Every active table assignment points to an active actor_reservations lock for the same
--    session/resource key and to a service_stations row with station_type='table'.
-- D. Every settled bill has amount_paid=amount_due and exactly one matching income financial event.
-- E. Refunded amounts never exceed paid amounts; refund events do not rewrite the sale event.
-- F. Every settlement line belongs to an order whose customer_visit_id equals the settlement visit.
-- G. Tips remain separately reconcilable through customer_tips and are not counted twice as sales.
-- H. Validate all cross-table/session/restaurant ownership in transactional tests; this script
--    reports metadata and does not replace those tests.
