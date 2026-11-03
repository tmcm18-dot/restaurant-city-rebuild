# Phase 2 — Block 10: simulation lifecycle and restaurant runtime

**Status:** design documented and published; not yet executed or validated in PostgreSQL.  
**Scope:** lifecycle of a restaurant session, simulation clock, task scheduling, arrivals, checkpoints, pause/resume, recovery and close reconciliation.

## 1. Purpose

This block describes how the restaurant simulation runs as a server-authoritative process. It connects the entities created in earlier blocks without redefining them.

The schema is a reconstruction model. It is not a claim that the original Playfish database used these table names or this exact implementation.

## 2. Reused structures

The following remain canonical and are not duplicated:

- `restaurant_sessions`: session identity, open/close timestamps, status and seed.
- `simulation_tasks`: scheduled work items.
- `customer_visits` and `customer_orders`: customer visits and orders.
- `service_jobs` and `service_job_events`: preparation and service workflow.
- `employee_work_sessions`: employee participation in a restaurant session.
- `actor_state_history`: actor state transitions.
- `inventory_reservations`, `recipe_consumption_runs` and inventory ledgers: stock reservation and consumption.
- `restaurant_financial_events` and `wallet_transactions`: financial reconciliation.
- `inventory_stock_snapshots` and `restaurant_layout_snapshots`: existing domain snapshots.

## 3. New tables

| Table | Responsibility |
|---|---|
| `simulation_profiles` | Version-scoped clock, scheduling, arrivals, pause and close policies, with evidence status. |
| `restaurant_session_configs` | Immutable profile/version/config snapshot selected for one session. |
| `simulation_clocks` | Current logical time, tick number and clock status. |
| `simulation_ticks` | Append-only record of each simulation step and its outcome. |
| `simulation_task_dependencies` | Explicit prerequisite graph between existing tasks. |
| `simulation_task_attempts` | Attempt history, worker, outcome and error details for each task. |
| `simulation_task_leases` | Temporary worker ownership and heartbeat/expiry for safe concurrent processing. |
| `customer_arrival_batches` | Scheduled batches of arrivals; counts and rules remain data-driven. |
| `simulation_state_snapshots` | Serialized state for checkpoints, pause, resume, close and recovery. |
| `simulation_checkpoints` | Verification and lifecycle of recoverable snapshots. |
| `restaurant_session_lifecycle_events` | Audit trail for open/start/pause/resume/close/interruption/recovery. |
| `simulation_session_metrics` | Optional operational measurements by session and tick. |

## 4. Runtime sequence

1. **Open:** create the existing `restaurant_sessions` row and record the lifecycle event.
2. **Configure:** select a `simulation_profiles` row for the applicable game version; save a session configuration snapshot and random seed.
3. **Start:** initialize the clock and make eligible tasks available.
4. **Tick:** advance logical time, identify due work, claim tasks, process dependencies and record outcomes.
5. **Generate arrivals:** process due `customer_arrival_batches`; create actual customer visits using the selected spawn profile. A batch is idempotent.
6. **Serve:** reuse the existing order, service-job, employee, actor-state and inventory-consumption workflows.
7. **Checkpoint:** serialize the minimum authoritative state needed to recover, while retaining event and ledger history.
8. **Pause:** stop logical-time advancement and new task claims; safely finish or abandon in-flight work according to task policy.
9. **Resume:** load a verified checkpoint, validate outstanding leases and due tasks, then restart ticking.
10. **Close:** stop new arrivals, apply the configured pending-work policy, resolve reservations, close employee work sessions and reconcile inventory and financial ledgers.

This is a proposed runtime sequence, not a verified historical sequence for every Restaurant City release.

## 5. Important consistency rules

- The server is authoritative. Client animation or a client-reported completion is not proof of a reward, sale or stock movement.
- A tick must commit atomically with the state changes and task outcomes it represents.
- A task lease prevents two workers from intentionally owning the same task at once. Lease expiry alone cannot prove that an earlier worker performed no side effect.
- Every externally visible side effect must be idempotent.
- Dependencies must be checked before a task is claimed or executed.
- Snapshots support recovery; append-only events and ledgers remain the audit source.
- Session close must reconcile existing orders, service jobs, employee work sessions, reservations, inventory and finances. It must not silently restore already-consumed ingredients.
- Cross-table ownership checks (restaurant/session/actor) require service-layer validation or database constraints/triggers.

## 6. Historical evidence and unknowns

The inspected community client source for build **0.9.143a** contains client-side simulation elements such as actor states, movement, waiter/chef behavior and service flow. That supports modeling a runtime and state transitions for that build.

It does **not**, by itself, establish the original server's tick duration, task queue implementation, worker leases, checkpoint format, customer arrival rates, exact preparation times, pause semantics or close reconciliation rules.

Accordingly:

- No tick interval or simulation speed is hardcoded.
- No customer arrival rate or customer count is seeded.
- No preparation duration, patience value or employee throughput is invented.
- Version-specific policies require evidence records before being marked confirmed.
- The tables in this block describe our reconstruction architecture, not original Playfish table names.

## 7. Validation still required

Before this schema is considered implementation-ready:

1. Apply all Phase 2 SQL files in dependency order to a clean PostgreSQL database.
2. Resolve migration-order and cross-file dependency issues.
3. Add constraints/triggers or service validations for session/restaurant ownership and task dependency cycles.
4. Test concurrent task claiming, lease expiry, retries and idempotent side effects.
5. Test pause/resume from a verified checkpoint and recovery after worker/process failure.
6. Test close reconciliation with queued orders, active service jobs, employee sessions and inventory reservations.
7. Verify snapshot checksums and compatibility across snapshot schema versions.
8. Add integration tests proving no duplicate financial, progression or inventory effects.

**Completion criterion for this block:** SQL and architecture documentation are published and retrieved from GitHub. This is a documentation milestone only; Phase 2 remains in progress until the schema is executed, validated and integrated.
