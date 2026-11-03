# Phase 2 — Block 23: database migrations, data evolution and compatibility

**Status:** schema and architecture documentation published; not executed or validated in PostgreSQL.  
**Purpose:** safely evolve the reconstructed game's database and import verified historical data without silently damaging player state.

## 1. Scope

This block defines two related but distinct workflows:

1. **Product migrations:** evolve the reconstruction's database schema and persisted game data between software releases.
2. **Historical data imports:** stage, inspect, map, validate and import recovered datasets while preserving provenance and rights status.

A migration is not the same as a backup, deployment or content publication. This block connects to those existing systems without replacing them.

## 2. New tables

| Table | Responsibility |
|---|---|
| `schema_components` | Track independently versioned database, content, API and configuration components. |
| `schema_migration_definitions` | Register migration identity, source/target versions, checksum, execution mode and rollback reference. |
| `schema_migration_dependencies` | Declare required and ordering dependencies between migrations. |
| `schema_migration_runs` | Record each execution by environment and deployment. |
| `schema_migration_step_runs` | Track ordered steps, progress checkpoints, row counts and errors. |
| `schema_migration_checks` | Record preflight, postflight, rollback and reconciliation checks. |
| `data_compatibility_rules` | Declare and verify compatibility between component versions. |
| `data_import_batches` | Track source datasets, rights status, validation, approval and import lifecycle. |
| `data_import_mapping_rules` | Map source fields to target entities and define transformations/null policy. |
| `data_import_records` | Track each source record, validation, quarantine and target mapping. |
| `data_reconciliation_runs` | Compare source and target totals after migration or import. |

## 3. Migration lifecycle

1. Register a migration with a unique key, component, source/target version and SHA-256 checksum.
2. Declare dependencies and verify that they have succeeded in the target environment.
3. Run preflight checks: current schema version, backup/restore readiness, application compatibility, free space and data invariants.
4. Execute ordered steps using the declared mode. Record checkpoints and outcomes.
5. Run postflight checks and reconciliation.
6. Mark the component version as current only after all required checks pass.
7. On failure, stop dependent releases, preserve logs/checkpoints and follow the documented recovery or rollback plan.

The metadata tables do not execute SQL. A separate migration runner must implement locking, transaction handling, retries, checkpoints and environment safeguards.

## 4. Safe evolution strategy

Prefer an expand-and-contract approach for changes that must coexist with older application builds:

- **Expand:** add nullable columns, new tables or compatible indexes.
- **Backfill:** populate new representations in restartable batches.
- **Validate:** compare old/new representations and check constraints.
- **Switch:** move application reads and writes to the new representation.
- **Contract:** remove obsolete structures only after old clients and application versions are no longer dependent on them.

Do not assume every database DDL statement can run inside one transaction. The migration definition explicitly distinguishes transactional, non-transactional, expand/contract and manual operations.

## 5. Player-state protection

Migrations must preserve:
- Player identity and account status.
- Player level and experience.
- Restaurant ownership, floors, tiles and placed objects.
- Wallet transactions and resulting balances.
- Inventory movements and stock.
- Recipe progress and unlocks.
- Employees, customer/session state and social relationships where retention is required.

Wallet and inventory ledgers are authoritative history. A migration must not erase ledger rows or silently recalculate balances from incomplete data. Any correction must use the relevant domain workflow and reconciliation.

## 6. Historical data import workflow

1. Register the source and record its description, format, checksum and rights status.
2. Inspect the dataset without executing untrusted content.
3. Define field mappings and explicit transformations.
4. Validate identifiers, types, duplicates, references and version compatibility.
5. Quarantine malformed, conflicting, unsupported or unauthorized records.
6. Obtain approval before import.
7. Import idempotently while preserving source locator and record hash.
8. Reconcile source and target counts and relationships.

Possible formats include CSV, JSON, XML, SQL exports and manually transcribed evidence. The format label does not establish that a file is authentic or complete. Binary metadata is not permission to redistribute protected game assets.

## 7. Compatibility

Compatibility is evaluated per component and version pair. A client build may be backward-compatible for reads but still require a migration before writes. Rules must distinguish verified compatibility from proposed or unsupported combinations.

Do not infer universal compatibility from one inspected historical client build. Version-specific behavior and recovered datasets must retain their provenance.

## 8. Failure, rollback and recovery

- Verify a usable backup/restore point before destructive migrations.
- Make backfills idempotent and restartable.
- Keep step-level checkpoints and error summaries.
- Stop dependent migrations after a failed prerequisite.
- Prefer forward repair when rollback could lose valid writes.
- If rollback is supported, use a tested rollback script/reference and verify it against the current state.
- Restore operations must follow the existing backup and disaster-recovery workflow.
- Reconcile after both successful migrations and recovery.

## 9. Historical evidence boundary

The available community research includes descriptions of versioned client/data structures and parsers for XML/BIN-like resources, but it does not establish the original production database migration framework or a complete official migration history. The schema and procedures here are reconstruction requirements, not claims about Playfish's internal tooling.

## 10. Validation required

1. Apply the DDL after referenced schema components and dependencies exist.
2. Test checksums, dependency ordering, locking and duplicate-run prevention.
3. Test transactional and non-transactional failure recovery.
4. Test resumable backfills and expand/contract deployment with old/new application versions.
5. Test player-state invariants, especially wallet and inventory ledgers.
6. Test import mapping, duplicate detection, quarantine, provenance and rights gates.
7. Reconcile record counts, foreign-key coverage, wallet totals, stock and unlocks.
8. Test restore from a verified backup before approving destructive migrations.

**Completion criterion:** SQL and documentation are published and retrieved from GitHub. No migration runner, historical import pipeline or PostgreSQL migration has been executed. Phase 2 remains in progress.
