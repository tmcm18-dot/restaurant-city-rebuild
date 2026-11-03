# Phase 2 — Block 18: backup, restore and disaster recovery

**Status:** SQL and architecture documentation published; not executed or validated in PostgreSQL.  
**Dependencies:** Blocks 2, 4, 9, 10, 11 and 17.  
**Scope:** backup policies, artifact inventory, restore points, recovery incidents, restore validation and recovery drills.

## 1. Objective

Define how the reconstructed service can recover player and restaurant progress after data loss, corruption, operator error, failed deployment or infrastructure outage.

This block models backup and restore operations. It does not create actual database dumps, configure object storage, schedule jobs or prove that a backup can be restored.

## 2. Existing recovery-related structures

- `simulation_state_snapshots` and `simulation_checkpoints` capture simulation state at defined points.
- `restaurant_session_lifecycle_events` records interruptions and recovery transitions.
- `wallet_transactions` and `inventory_movements` preserve financial and stock movements.
- `shop_purchases` and `reward_grants` preserve purchase and reward outcomes.
- `server_events` and `api_command_receipts` help trace committed commands and emitted changes.
- `security_audit_events` and integrity cases support incident investigation.

A simulation checkpoint is not a database backup. A ledger is not a substitute for a consistent snapshot. Recovery must combine a verified backup with the required transaction logs and domain validation.

## 3. New tables

| Table | Responsibility |
|---|---|
| `backup_policies` | Scope, method, schedule metadata, retention and security requirements. |
| `backup_runs` | Execution history, source consistency markers and outcome. |
| `backup_artifacts` | Storage references, size, checksum, encryption metadata and verification state. |
| `backup_scope_entries` | Which players, restaurants, sessions or table groups were included. |
| `restore_points` | Named points eligible for a recovery operation. |
| `recovery_incidents` | Data loss, corruption, outage and recovery incident lifecycle. |
| `restore_jobs` | Approved recovery operation and target environment/scope. |
| `restore_validation_checks` | Reusable integrity and compatibility checks. |
| `restore_validation_results` | Per-job evidence from each validation check. |
| `recovery_drills` | Planned and measured recovery exercises. |

## 4. Backup strategy

A production deployment should define, test and document a combination appropriate to its database and hosting platform:

1. Consistent full backups.
2. Incremental backups where supported.
3. Transaction-log/WAL archiving for point-in-time recovery.
4. Offsite or separate-failure-domain copies.
5. Encryption at rest and in transit.
6. Checksums and periodic integrity verification.
7. Retention rules, legal holds and controlled deletion.
8. Backup monitoring and alerting for missed or failed runs.

The schema intentionally stores only storage references and secret-manager references. It must never contain storage credentials or encryption keys.

## 5. Restore strategy

1. Open a recovery incident and identify affected data and time window.
2. Select a restore point whose artifacts and consistency status have been verified.
3. Restore into an isolated environment.
4. Apply transaction logs only when the base backup and log chain are complete and verified.
5. Run schema, referential-integrity, ownership, wallet-ledger, inventory-ledger and simulation-state checks.
6. Compare restored data with command receipts, server events and domain ledgers.
7. Approve production cutover only after required checks pass.
8. Preserve incident evidence and record the final recovery outcome.

A player- or restaurant-scoped restore is especially sensitive: restoring only one table can break relationships between wallet, purchases, rewards, stock, unlocks and placed objects. Scope-specific recovery must preserve domain transaction consistency.

## 6. Recovery objectives

Two operational measures must be agreed by the project before production:

- **RPO (Recovery Point Objective):** maximum acceptable amount of data loss measured in time.
- **RTO (Recovery Time Objective):** maximum acceptable time to restore service.

Do not assign arbitrary numbers. Measure them through recovery drills and compare actual results with approved service requirements.

## 7. Historical evidence limits

The recovered Restaurant City client and community server material do not establish the original Playfish backup cadence, storage topology, retention periods, disaster-recovery targets or exact restore procedures.

The tables in this block are a modern operational design for the reconstruction, not recovered historical implementation details.

## 8. Acceptance and validation

1. Apply the schema after the player, simulation, economy, inventory and security tables.
2. Verify foreign keys and scope constraints.
3. Produce a real backup using the selected database platform outside this schema.
4. Verify artifact checksums and encryption metadata.
5. Restore into an isolated environment.
6. Validate wallet balances against wallet transactions.
7. Validate stock projections against inventory movements.
8. Validate purchases, rewards, unlocks and ownership references.
9. Test point-in-time recovery with a verified base backup and complete transaction-log chain.
10. Run a recovery drill and record measured RTO/RPO.
11. Confirm backup retention and incident preservation rules.
12. Document who can approve, execute and reverse a restore.

**Completion criterion for this block:** schema and documentation are published and retrievable. Real backup jobs, offsite storage, retention automation, restore tooling, recovery drills and PostgreSQL validation remain pending. Phase 2 remains in progress.
