# Phase 2 — Block 21: internal game administration and operator tooling

**Status:** schema and architecture documentation published; not executed or validated in PostgreSQL.  
**Scope:** internal operator workspaces, support, moderation, content review, economy adjustment requests, dashboards and administrative audit.

## 1. Purpose

Define a secure internal control plane for operating the reconstructed game. The admin interface is separate from player-facing game screens. It must use authorized server-side commands and existing domain services rather than direct database edits.

This is a proposed reconstruction architecture, not a claim that the original Playfish admin console had these screens or tables.

## 2. Reused systems

- `security_roles`, `security_permissions`, `security_role_permissions` and `player_role_assignments` provide authorization primitives.
- `security_audit_events`, `security_enforcement_actions` and `security_risk_signals` remain the security record.
- `players`, `restaurants`, `wallets`, `wallet_transactions`, `shop_purchases`, `reward_grants` and inventory ledgers remain authoritative game data.
- Existing content/version/evidence tables remain the source of catalog and historical provenance.
- `observability_metric_definitions`, `observability_incidents` and health checks provide operational signals.

The block does not create another player directory, wallet, event catalog, role system or metrics warehouse.

## 3. New tables

| Table | Responsibility |
|---|---|
| `admin_workspaces` | Separate operational areas and environments. |
| `admin_saved_views` | Reusable, permission-scoped search and dashboard views. |
| `admin_support_cases` | Player support queue linked to accounts, restaurants and incidents. |
| `admin_moderation_cases` | Reports, evidence, investigation and moderation lifecycle. |
| `admin_content_change_sets` | Versioned proposals for catalog, event, UI and localization changes. |
| `admin_content_change_entries` | Proposed before/after snapshots and evidence links. |
| `admin_economy_adjustment_requests` | Reviewed requests for exceptional wallet adjustments. |
| `admin_action_records` | Auditable administrative action requests and outcomes. |
| `admin_dashboard_metric_bindings` | Dashboard widgets bound to the existing observability metric catalogue. |

## 4. Main workflows

### Player and restaurant support
Authorized staff search by approved identifiers, inspect only the data required for the case, and link a support case to a player, restaurant, security event or operational incident. Sensitive fields are masked unless a specific permission and case purpose allow access.

### Catalog and content management
Recipe, ingredient, item, event, promotion, UI and localization edits are prepared as change sets. Each entry records the proposed operation, before/after snapshot and evidence reference where applicable. Publication requires review, approval and compatibility with the target game version. Rollback is represented as a new change set, preserving history.

### Economy corrections
Staff cannot edit wallet balances directly. An exceptional correction is a request with player, wallet, amount, reason and reviewer. After approval, a server-side operation writes an idempotent wallet ledger transaction and marks the request applied in the same transaction. The ledger remains authoritative.

### Moderation
Reports enter a triage/investigation workflow. A report or risk signal is not proof. Any restriction must use the security enforcement workflow, with reasons, evidence, expiry/reversal path and appropriate review.

### Operations dashboard
Workspace widgets bind to the existing metric definitions and incident records. This avoids a second metrics source and keeps operational dashboard values traceable to observability.

## 5. Roles and separation of duties

Administrative permissions are assigned through the existing security role model. Suggested permission areas include player lookup, support case handling, moderation review, content editing, content approval, economy adjustment review, incident operations and system configuration.

Apply least privilege, environment scoping, case-based access and deny-by-default behavior. High-impact operations should require a different requester and approver. Privileged reads and all mutations should be audited.

## 6. Security and integrity requirements

1. No direct database writes from the browser or admin UI.
2. Every operation is checked server-side for role, permission, scope, environment and current state.
3. Use idempotency keys for retryable commands and prevent replay.
4. Require reason codes and immutable audit records for sensitive actions.
5. Never expose passwords, session tokens, recovery secrets, payment credentials or raw authentication headers.
6. Avoid broad exports of player data; apply masking, retention and access logging.
7. Do not grant currency or items by editing projections; use authoritative ledgers and reward workflows.
8. Content publication must preserve version history and evidence provenance.

## 7. Historical evidence and unknowns

The inspected community client and public architecture material do not provide a complete, verified Restaurant City internal admin interface or its permission model. The tables and workflows here are proposed operational capabilities for the reconstruction. No original admin screen, role name, endpoint or moderation policy is asserted as historically confirmed.

## 8. Validation required

1. Apply migrations after all referenced Phase 2 tables exist.
2. Verify foreign keys, uniqueness, permission checks and role scope in PostgreSQL.
3. Test denial-by-default and cross-player/cross-restaurant access attempts.
4. Test support case access, moderation evidence and appeal/reversal workflows.
5. Test content change review, approval, publication and rollback against game versions.
6. Test economy adjustment approval, separation of duties, idempotency and wallet ledger consistency.
7. Verify every sensitive read and mutation creates an auditable record.
8. Test dashboard metric bindings and ensure no sensitive dimensions leak into broad views.

**Completion criterion for this block:** SQL and documentation are published and retrieved from GitHub. No admin panel, admin API, staff account workflow or operational permission set has been deployed. Phase 2 remains in progress until PostgreSQL validation and end-to-end security tests are complete.
