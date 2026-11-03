# Phase 2 — Block 20: quality assurance, integration testing and acceptance

**Status:** test-management schema and architecture documentation published; not executed or validated in PostgreSQL. No test suite is claimed to have run.  
**Scope:** unit, integration, system, end-to-end, regression, security, performance, recovery, accessibility, compatibility and acceptance testing.

## 1. Purpose

Define repeatable evidence for deciding whether each reconstructed subsystem works alone and in combination. A test specification is not a test result; a passing result must identify the exact build, source commit and environment tested.

This block creates a QA catalogue and result ledger. It does not implement the game, generate all test scripts or certify the current schema.

## 2. Reused structures

The QA model references existing structures:

- `game_versions` and `evidence_records` for version/evidence context.
- `observability_incidents` for operational incidents associated with failures.
- Existing API, simulation, security, recovery, performance and compatibility models for the system under test.

It does not duplicate player, restaurant, wallet, inventory, session, simulation or observability state.

## 3. New tables

| Table | Responsibility |
|---|---|
| `qa_test_suites` | Group tests by purpose and subsystem. |
| `qa_test_cases` | Preconditions, fixtures, steps and expected results. |
| `qa_test_case_dependencies` | Explicit test prerequisites. |
| `qa_test_runs` | Build, commit, environment, runner and run status. |
| `qa_test_results` | Actual outcomes, attempts and evidence. |
| `qa_defects` | Defect lifecycle, severity, reproduction and resolution. |
| `qa_test_result_defects` | Links failures and regressions to defects. |
| `qa_acceptance_criteria` | Objective release/module acceptance requirements. |
| `qa_acceptance_evaluations` | Evaluation of criteria against a specific run. |
| `qa_module_coverage` | Maps tests to modules and risk/control areas. |

## 4. Required test families

### Unit tests
- Recipe ingredient parsing, repeated ingredients and category mapping.
- Inventory arithmetic, capacity checks and stock movement invariants.
- Wallet ledger arithmetic and progression calculations.
- Tile projection, footprint/rotation and navigation primitives.
- State-transition validation and idempotency-key handling.

### Integration tests
- Purchase → wallet ledger → inventory grant.
- Recipe preparation → reservation → ingredient consumption → stock movement.
- Customer order → service job → employee action → payment/tip outcome.
- Command receipt → domain transaction → server event → client cursor.
- Session pause/resume → simulation checkpoint → recovery.
- Reward claim → event eligibility → one-time grant.

### System and end-to-end tests
- Create account, create restaurant, place objects, open restaurant, serve customers and persist progress.
- Reconnect after interruption and reconcile server-authoritative state.
- Complete a time-limited event without duplicate rewards.
- Restore a player/restaurant into an isolated target and validate ledger consistency.

### Security and abuse tests
- Unauthorized restaurant/resource mutation.
- Replayed command, duplicate request and same idempotency key with altered payload.
- Expired/revoked session, blocked build and insufficient scope.
- Client attempts to forge price, balance, XP, stock or reward.
- Rate-limit behavior and recovery challenge reuse/expiry.

### Performance, accessibility and compatibility
- Load and concurrency tests using measured baselines.
- Keyboard, pointer/touch, focus, contrast and assistive-technology checks where applicable.
- Exact runtime/build compatibility matrix.
- Asset loading, network interruption and simulation backlog scenarios.

## 5. Critical invariants

The following require explicit automated tests before release:

1. Wallet and inventory changes are transactional and cannot create or destroy value through retries.
2. A player cannot mutate another player's restaurant or resources without authorization.
3. Every purchase, reward and event claim is idempotent.
4. Inventory consumption cannot exceed available unreserved stock.
5. A simulation task cannot be completed twice with duplicate side effects.
6. Client synchronization cannot silently skip an event sequence or overwrite newer server state.
7. Restores preserve consistency among wallet, purchases, rewards, inventory and progression.
8. Security logs and diagnostic traces do not expose credentials or secrets.

## 6. Acceptance policy

A module may be considered accepted only when:

- Its required test cases are approved and traceable to module requirements.
- The run records exact build identifier, source commit and test environment.
- All blocker/critical cases pass; no unresolved blocker or critical defect remains.
- Failed cases have linked defects and retests; historical failures are retained.
- Required integration and regression suites pass after the final relevant change.
- Security, data-integrity and recovery criteria are met where applicable.
- Any waiver has a written reason and authorized review.

A run with skipped, blocked, missing or inconclusive required cases is not a clean pass. Acceptance is scoped to the exact version/build/environment tested, not every historical release.

## 7. Test data and safety

Use synthetic accounts, restaurants, balances and inventory. Isolate destructive recovery tests from production. Do not store passwords, bearer tokens, payment credentials or private player data in fixtures, logs or defect reports. Preserve source fixtures and deterministic random seeds when a test requires reproducibility.

## 8. Historical evidence and unknowns

The inspected community client provides code-level behavior for one 0.9.143a build, which can inform targeted regression tests for that build. It does not provide a complete official test plan or prove that every behavior is identical across 2009–2012.

The test catalogue therefore separates exact-build observations from reconstructed requirements and modern quality targets. No historical acceptance threshold or test result is invented.

## 9. Validation required

1. Apply the QA migration after all referenced Phase 2 tables exist.
2. Verify foreign keys, uniqueness, dependency-cycle handling and status constraints in PostgreSQL.
3. Populate a first approved test catalogue with traceability to requirements and modules.
4. Implement automated unit/integration suites in the application repository.
5. Execute tests against a clean database and representative synthetic fixtures.
6. Add concurrency, retry, replay, restore and failure-injection scenarios.
7. Publish machine-readable test reports and link failures to defects.
8. Define and approve release gates for each supported build/runtime.

**Completion criterion for this block:** SQL and architecture documentation are published and retrieved from GitHub. This is a documentation milestone only; no tests have been executed and no module is certified as passing. Phase 2 remains in progress until PostgreSQL validation, test implementation and execution are complete.
