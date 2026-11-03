-- Phase 2 PostgreSQL schema smoke tests.
-- Read-only assertions. Run after all Phase 2 schema files and the integration audit.

DO $smoke$
DECLARE
  required_table TEXT;
  missing_tables TEXT[] := ARRAY[]::TEXT[];
  required_tables TEXT[] := ARRAY[
    'game_versions','players','restaurants','restaurant_sessions',
    'wallet_transactions','restaurant_financial_events','customer_visits',
    'customer_orders','service_stations','actor_reservations','service_jobs',
    'inventory_movements','recipe_versions','item_versions',
    'player_client_sessions','api_command_receipts','asset_packages',
    'ui_screen_definitions','locale_definitions','simulation_ticks',
    'customer_satisfaction_events','customer_feedback_submissions',
    'customer_identity_profiles','customer_acquisition_campaigns',
    'customer_queue_entries','customer_queue_seating_links',
    'customer_seating_groups','customer_seating_group_members',
    'restaurant_table_assignments','restaurant_table_turnover_events',
    'customer_tips','customer_bill_settlements','customer_bill_settlement_lines',
    'economy_metric_definitions','security_roles','analytics_events',
    'performance_test_runs','recovery_incidents','observability_metric_definitions',
    'observability_metric_samples','observability_service_metric_samples',
    'observability_alert_rules','observability_incidents','admin_workspaces',
    'qa_test_runs','release_definitions','schema_migration_runs'
  ];
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_namespace WHERE nspname='rc2') THEN
    RAISE EXCEPTION 'Schema rc2 was not created';
  END IF;

  FOREACH required_table IN ARRAY required_tables LOOP
    IF to_regclass(format('rc2.%I', required_table)) IS NULL THEN
      missing_tables := array_append(missing_tables, required_table);
    END IF;
  END LOOP;

  IF cardinality(missing_tables) > 0 THEN
    RAISE EXCEPTION 'Missing required tables: %', array_to_string(missing_tables, ', ');
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE connamespace='rc2'::regnamespace AND contype='f' AND NOT convalidated
  ) THEN
    RAISE EXCEPTION 'Unvalidated foreign keys remain in rc2';
  END IF;

  IF EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE connamespace='rc2'::regnamespace AND contype='c' AND NOT convalidated
  ) THEN
    RAISE EXCEPTION 'Unvalidated check constraints remain in rc2';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_indexes
    WHERE schemaname='rc2' AND indexname='uq_active_actor_reservation'
      AND indexdef ILIKE '%WHERE%'
  ) THEN
    RAISE EXCEPTION 'Active actor reservation uniqueness index is missing or not partial';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_indexes
    WHERE schemaname='rc2' AND indexname='uq_active_table_assignment_per_station'
      AND indexdef ILIKE '%WHERE%'
  ) THEN
    RAISE EXCEPTION 'Active table assignment uniqueness index is missing or not partial';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_indexes
    WHERE schemaname='rc2' AND indexname='uq_active_customer_seating_group_member'
      AND indexdef ILIKE '%WHERE%'
  ) THEN
    RAISE EXCEPTION 'Active seating group membership uniqueness index is missing or not partial';
  END IF;
END
$smoke$;

SELECT
  (SELECT count(*) FROM information_schema.tables WHERE table_schema='rc2' AND table_type='BASE TABLE') AS rc2_tables,
  (SELECT count(*) FROM pg_constraint WHERE connamespace='rc2'::regnamespace AND contype='f') AS foreign_keys,
  (SELECT count(*) FROM pg_constraint WHERE connamespace='rc2'::regnamespace AND contype='c') AS check_constraints,
  (SELECT count(*) FROM pg_indexes WHERE schemaname='rc2') AS indexes;
